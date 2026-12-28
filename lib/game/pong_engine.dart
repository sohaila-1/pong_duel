import 'dart:math';

import 'game_config.dart';
import 'game_phase.dart';

/// Moteur du jeu : règles, mouvements et collisions.
///
/// Ce fichier n'importe rien de Flutter : il ne dessine rien et peut donc
/// être testé seul.
class PongEngine {
  PongEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  GamePhase phase = const Menu();

  double ballX = GameConfig.worldWidth / 2;
  double ballY = GameConfig.worldHeight / 2;
  double ballVx = 0;
  double ballVy = 0;

  /// Position horizontale du centre de chaque raquette.
  double topPaddleX = GameConfig.worldWidth / 2;
  double bottomPaddleX = GameConfig.worldWidth / 2;

  /// Direction demandée au clavier : -1 (gauche), 0 ou 1 (droite).
  double topDirection = 0;
  double bottomDirection = 0;

  int topScore = 0;
  int bottomScore = 0;

  double _ballSpeed = GameConfig.ballStartSpeed;
  double _serveTimer = 0;
  double _accumulator = 0;

  static const double topPaddleY = GameConfig.paddleMargin;
  static const double bottomPaddleY =
      GameConfig.worldHeight - GameConfig.paddleMargin;

  /// Vrai pendant l'attente avant un service : la balle est immobile.
  bool get isServing => _serveTimer > 0;

  void start() {
    topScore = 0;
    bottomScore = 0;
    topPaddleX = GameConfig.worldWidth / 2;
    bottomPaddleX = GameConfig.worldWidth / 2;
    topDirection = 0;
    bottomDirection = 0;
    _accumulator = 0;
    _serve(_random.nextBool() ? PlayerSide.top : PlayerSide.bottom);
    phase = const Playing();
  }

  void pause() {
    if (phase is Playing) phase = const Paused();
  }

  void resume() {
    if (phase is! Paused) return;
    // Une commande relâchée pendant la pause ne doit pas rester active.
    topDirection = 0;
    bottomDirection = 0;
    phase = const Playing();
  }

  void backToMenu() => phase = const Menu();

  /// Place directement une raquette (contrôle tactile).
  void movePaddleTo(PlayerSide side, double worldX) {
    if (phase is! Playing) return;
    final x = _clampPaddle(worldX);
    if (side == PlayerSide.top) {
      topPaddleX = x;
    } else {
      bottomPaddleX = x;
    }
  }

  /// Fait avancer le jeu de [dt] secondes.
  ///
  /// Le temps écoulé est mis en réserve, puis consommé par pas fixes :
  /// le jeu va donc à la même vitesse à 60 ou à 120 FPS.
  void update(double dt) {
    if (phase is! Playing) return;
    _accumulator += min(dt, GameConfig.maxFrameTime);
    while (_accumulator >= GameConfig.fixedStep && phase is Playing) {
      _step(GameConfig.fixedStep);
      _accumulator -= GameConfig.fixedStep;
    }
  }

  /// Déplace les raquettes selon les touches enfoncées.
  void movePaddles(double dt) {
    final distance = GameConfig.paddleSpeed * dt;
    topPaddleX = _clampPaddle(topPaddleX + topDirection * distance);
    bottomPaddleX = _clampPaddle(bottomPaddleX + bottomDirection * distance);
  }

  void _step(double dt) {
    movePaddles(dt);

    if (_serveTimer > 0) {
      _serveTimer -= dt;
      return;
    }

    ballX += ballVx * dt;
    ballY += ballVy * dt;

    _bounceOnWalls();

    // On ne teste que la raquette vers laquelle la balle se dirige.
    if (ballVy < 0 && _touchesPaddle(topPaddleX, topPaddleY)) {
      _bounceOnPaddle(topPaddleX, topPaddleY, 1);
    } else if (ballVy > 0 && _touchesPaddle(bottomPaddleX, bottomPaddleY)) {
      _bounceOnPaddle(bottomPaddleX, bottomPaddleY, -1);
    }

    if (ballY < -GameConfig.ballRadius) {
      _scorePoint(PlayerSide.bottom);
    } else if (ballY > GameConfig.worldHeight + GameConfig.ballRadius) {
      _scorePoint(PlayerSide.top);
    }
  }

  void _bounceOnWalls() {
    const minX = GameConfig.ballRadius;
    const maxX = GameConfig.worldWidth - GameConfig.ballRadius;
    if (ballX < minX) {
      ballX = minX;
      ballVx = ballVx.abs();
    } else if (ballX > maxX) {
      ballX = maxX;
      ballVx = -ballVx.abs();
    }
  }

  /// Collision entre un cercle (la balle) et un rectangle (la raquette) :
  /// on cherche le point du rectangle le plus proche du centre de la balle,
  /// puis on compare sa distance au rayon.
  bool _touchesPaddle(double paddleX, double paddleY) {
    const halfWidth = GameConfig.paddleWidth / 2;
    const halfHeight = GameConfig.paddleHeight / 2;
    final nearestX = ballX.clamp(paddleX - halfWidth, paddleX + halfWidth);
    final nearestY = ballY.clamp(paddleY - halfHeight, paddleY + halfHeight);
    final dx = ballX - nearestX;
    final dy = ballY - nearestY;
    // Comparer les carrés évite de calculer une racine carrée.
    return dx * dx + dy * dy <= GameConfig.ballRadius * GameConfig.ballRadius;
  }

  /// Renvoie la balle. Plus elle touche loin du centre de la raquette,
  /// plus elle repart en biais. [directionY] : 1 vers le bas, -1 vers le haut.
  void _bounceOnPaddle(double paddleX, double paddleY, double directionY) {
    final offset = ((ballX - paddleX) / (GameConfig.paddleWidth / 2)).clamp(
      -1.0,
      1.0,
    );
    _ballSpeed = min(
      _ballSpeed * GameConfig.ballSpeedUp,
      GameConfig.ballMaxSpeed,
    );
    _launchBall(offset * GameConfig.maxBounceAngle, directionY);
    // On replace la balle au bord de la raquette pour qu'elle n'y reste
    // pas coincée.
    ballY =
        paddleY +
        directionY * (GameConfig.paddleHeight / 2 + GameConfig.ballRadius);
  }

  void _launchBall(double angle, double directionY) {
    ballVx = _ballSpeed * sin(angle);
    ballVy = _ballSpeed * cos(angle) * directionY;
  }

  void _scorePoint(PlayerSide scorer) {
    if (scorer == PlayerSide.top) {
      topScore++;
    } else {
      bottomScore++;
    }
    final score = scorer == PlayerSide.top ? topScore : bottomScore;
    if (score >= GameConfig.winningScore) {
      phase = GameOver(scorer);
    } else {
      // La balle est servie vers le joueur qui vient de perdre le point.
      _serve(scorer == PlayerSide.top ? PlayerSide.bottom : PlayerSide.top);
    }
  }

  void _serve(PlayerSide towards) {
    ballX = GameConfig.worldWidth / 2;
    ballY = GameConfig.worldHeight / 2;
    _ballSpeed = GameConfig.ballStartSpeed;
    _serveTimer = GameConfig.serveDelay;
    final angle = (_random.nextDouble() * 2 - 1) * GameConfig.maxServeAngle;
    _launchBall(angle, towards == PlayerSide.top ? -1 : 1);
  }

  double _clampPaddle(double x) => x.clamp(
    GameConfig.paddleWidth / 2,
    GameConfig.worldWidth - GameConfig.paddleWidth / 2,
  );
}
