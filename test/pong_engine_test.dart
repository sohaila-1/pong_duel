import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/game/game_config.dart';
import 'package:pong_duel/game/game_phase.dart';
import 'package:pong_duel/game/pong_engine.dart';

/// Moteur en cours de partie, une fois l'attente du service terminée.
PongEngine readyEngine() {
  final engine = PongEngine(random: Random(1))..start();
  for (var i = 0; i < 125; i++) {
    engine.update(GameConfig.fixedStep);
  }
  return engine;
}

void main() {
  test('la balle va à la même vitesse à 30 et à 60 FPS', () {
    final slow = PongEngine(random: Random(1))..start();
    final fast = PongEngine(random: Random(1))..start();
    for (var i = 0; i < 45; i++) {
      slow.update(1 / 30);
    }
    for (var i = 0; i < 90; i++) {
      fast.update(1 / 60);
    }
    // Tolérance : un seul pas de simulation.
    expect(slow.ballY, closeTo(fast.ballY, 10));
    expect(slow.ballY, isNot(GameConfig.worldHeight / 2));
  });

  test('la balle rebondit sur un mur', () {
    final engine = readyEngine()
      ..ballX = GameConfig.ballRadius + 1
      ..ballY = GameConfig.worldHeight / 2
      ..ballVx = -600
      ..ballVy = 100;
    engine.update(GameConfig.fixedStep);
    engine.update(GameConfig.fixedStep);
    expect(engine.ballVx, 600);
  });

  test('la raquette du bas renvoie la balle vers le haut', () {
    final engine = readyEngine()
      ..ballX = GameConfig.worldWidth / 2
      ..ballY = PongEngine.bottomPaddleY - 40
      ..ballVx = 0
      ..ballVy = 700;
    for (var i = 0; i < 5; i++) {
      engine.update(GameConfig.fixedStep);
    }
    expect(engine.ballVy, lessThan(0));
  });

  test('une balle ratée donne un point à l\'adversaire', () {
    final engine = readyEngine()
      ..ballX = 50
      ..ballY = GameConfig.worldHeight + 15
      ..ballVx = 0
      ..ballVy = 700;
    for (var i = 0; i < 5; i++) {
      engine.update(GameConfig.fixedStep);
    }
    expect(engine.topScore, 1);
    expect(engine.bottomScore, 0);
  });

  test('la partie se termine au score gagnant', () {
    final engine = readyEngine()
      ..topScore = GameConfig.winningScore - 1
      ..ballX = 50
      ..ballY = GameConfig.worldHeight + 15
      ..ballVx = 0
      ..ballVy = 700;
    for (var i = 0; i < 5; i++) {
      engine.update(GameConfig.fixedStep);
    }
    final phase = engine.phase;
    expect(phase, isA<GameOver>());
    expect((phase as GameOver).winner, PlayerSide.top);
  });

  test('la reprise annule les commandes d\'avant la pause', () {
    final engine = readyEngine()
      ..bottomDirection = 1
      ..pause()
      ..resume();
    final x = engine.bottomPaddleX;
    engine.update(0.05);
    expect(engine.bottomPaddleX, x);
  });

  test('rien ne bouge pendant la pause', () {
    final engine = readyEngine()..pause();
    final y = engine.ballY;
    engine.update(0.05);
    expect(engine.ballY, y);
  });
}
