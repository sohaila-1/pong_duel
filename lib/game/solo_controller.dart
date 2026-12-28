import 'dart:math';

import 'package:flutter/foundation.dart';

import 'ball_predictor.dart';
import 'game_config.dart';
import 'game_controller.dart';
import 'game_phase.dart';
import 'pong_engine.dart';

/// Calcule l'arrivée de la balle, sans bloquer l'affichage.
typedef BallPredictor = Future<double> Function(
  ({BallShot shot, double targetY}) request,
);

/// `compute` lance le calcul dans un Isolate. Sur le web, où les Isolates
/// n'existent pas, il l'exécute normalement.
Future<double> _predictInIsolate(({BallShot shot, double targetY}) request) =>
    compute(predictBallX, request);

/// Partie contre l'ordinateur, qui joue en haut.
///
/// À chaque balle qui monte, il demande une seule fois où elle va arriver,
/// puis déplace sa raquette vers ce point. Pour rester battable, il est plus
/// lent que le joueur et ne vise pas parfaitement.
class SoloController extends GameController {
  SoloController({
    super.engine,
    Random? random,
    this._predictor = _predictInIsolate,
  }) : _random = random ?? Random();

  final Random _random;
  final BallPredictor _predictor;

  static const double _center = GameConfig.worldWidth / 2;

  /// Hauteur de la balle quand elle touche la raquette du haut.
  static const double _contactY =
      PongEngine.topPaddleY +
      GameConfig.paddleHeight / 2 +
      GameConfig.ballRadius;

  /// Échange en cours. S'il change, l'ordinateur doit revoir sa position.
  ({bool isRising, int top, int bottom})? _rally;

  double _targetX = _center;

  @override
  PlayerSide get localSide => PlayerSide.bottom;

  @override
  void tick(double dt) {
    super.tick(dt);
    if (engine.phase is! Playing) return;
    _watchBall();
    _moveComputer();
  }

  /// Détecte une nouvelle balle : elle a changé de sens, ou un point vient
  /// d'être marqué.
  void _watchBall() {
    final rally = (
      isRising: engine.ballVy < 0,
      top: engine.topScore,
      bottom: engine.bottomScore,
    );
    if (rally == _rally) return;
    _rally = rally;
    // Le temps du calcul, ou si la balle s'éloigne, il se replace au centre.
    _targetX = _center;
    if (rally.isRising) _aim(rally);
  }

  Future<void> _aim(({bool isRising, int top, int bottom}) rally) async {
    final arrivalX = await _predictor((
      shot: (
        x: engine.ballX,
        y: engine.ballY,
        vx: engine.ballVx,
        vy: engine.ballVy,
      ),
      targetY: _contactY,
    ));
    // La réponse arrive plus tard : on l'ignore si l'échange a changé.
    if (rally != _rally) return;
    final error = (_random.nextDouble() * 2 - 1) * GameConfig.computerAimError;
    _targetX = arrivalX + error;
  }

  /// Va vers la cible, en ralentissant à l'approche pour ne pas trembler.
  void _moveComputer() {
    final distance = _targetX - engine.topPaddleX;
    engine.topDirection =
        (distance / GameConfig.computerSlowDistance).clamp(-1.0, 1.0) *
        GameConfig.computerSpeed;
  }
}
