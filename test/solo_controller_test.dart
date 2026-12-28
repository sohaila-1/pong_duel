import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/game/ball_predictor.dart';
import 'package:pong_duel/game/game_config.dart';
import 'package:pong_duel/game/game_phase.dart';
import 'package:pong_duel/game/pong_engine.dart';
import 'package:pong_duel/game/solo_controller.dart';

/// Joue une partie entière, sans Isolate pour aller plus vite, et donne le
/// vainqueur. [playerX] donne la position de la raquette du joueur.
Future<PlayerSide> playMatch(
  int seed,
  double Function(PongEngine engine) playerX,
) async {
  final controller = SoloController(
    engine: PongEngine(random: Random(seed)),
    random: Random(seed),
    predictor: (request) async => predictBallX(request),
  )..start();
  addTearDown(controller.dispose);
  final engine = controller.engine;
  // Au plus 30 minutes de jeu, pour ne jamais bloquer les tests.
  for (var i = 0; i < 30 * 60 * 60; i++) {
    engine.movePaddleTo(PlayerSide.bottom, playerX(engine));
    controller.tick(1 / 60);
    await null; // Laisse arriver la réponse du calcul.
    final phase = engine.phase;
    if (phase is GameOver) return phase.winner;
  }
  fail('La partie ne se termine pas');
}

void main() {
  const contactY =
      PongEngine.topPaddleY +
      GameConfig.paddleHeight / 2 +
      GameConfig.ballRadius;
  const BallShot shot = (x: 450, y: 1400, vx: 900, vy: -700);

  test('la prévision donne le même résultat que le moteur', () {
    final engine = PongEngine(random: Random(1))..start();
    while (engine.isServing) {
      engine.update(GameConfig.fixedStep);
    }
    engine
      ..topPaddleX = GameConfig.paddleWidth / 2
      ..ballX = shot.x
      ..ballY = shot.y
      ..ballVx = shot.vx
      ..ballVy = shot.vy;
    while (engine.ballY > contactY) {
      engine.update(GameConfig.fixedStep);
    }
    final predicted = predictBallX((shot: shot, targetY: contactY));
    // Tolérance : un seul pas de simulation.
    expect(predicted, closeTo(engine.ballX, 10));
  });

  test('une balle qui descend ne bloque pas la prévision', () {
    const down = (x: 300.0, y: 800.0, vx: 100.0, vy: 700.0);
    expect(predictBallX((shot: down, targetY: contactY)), 300);
  });

  test('le calcul donne le même résultat dans un Isolate', () async {
    const request = (shot: shot, targetY: contactY);
    expect(await compute(predictBallX, request), predictBallX(request));
  });

  test('l\'ordinateur ne demande qu\'un calcul par balle', () async {
    var calls = 0;
    final controller = SoloController(
      engine: PongEngine(random: Random(1)),
      predictor: (request) async {
        calls++;
        return 450;
      },
    )..start();
    addTearDown(controller.dispose);
    controller.engine
      ..ballVx = 0
      ..ballVy = -700;
    for (var i = 0; i < 60; i++) {
      controller.tick(1 / 60);
    }
    expect(calls, 1);
  });

  test('une réponse arrivée trop tard est ignorée', () async {
    final answer = Completer<double>();
    final controller = SoloController(
      engine: PongEngine(random: Random(1)),
      predictor: (_) => answer.future,
    )..start();
    addTearDown(controller.dispose);
    controller.engine.ballVy = -700;
    controller.tick(1 / 60);
    controller.engine.ballVy = 700; // La balle est repartie entre-temps.
    controller.tick(1 / 60);
    answer.complete(800);
    await answer.future;
    await null;
    controller.tick(1 / 60);
    expect(controller.engine.topDirection, 0);
  });

  test('un joueur immobile perd', () async {
    for (var seed = 0; seed < 10; seed++) {
      final winner = await playMatch(seed, (_) => 0);
      expect(winner, PlayerSide.top, reason: 'partie $seed');
    }
  });

  test('un joueur qui suit bien la balle gagne', () async {
    for (var seed = 0; seed < 10; seed++) {
      final winner = await playMatch(seed, (engine) => engine.ballX);
      expect(winner, PlayerSide.bottom, reason: 'partie $seed');
    }
  });
}
