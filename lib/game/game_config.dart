import 'dart:math';

/// Tous les réglages du jeu, au même endroit.
///
/// Les distances sont en « unités monde » : le terrain fait toujours
/// 900 x 1600, quelle que soit la taille réelle de l'écran.
abstract final class GameConfig {
  static const double worldWidth = 900;
  static const double worldHeight = 1600;

  static const double paddleWidth = 220;
  static const double paddleHeight = 32;
  static const double paddleMargin = 100;

  /// Vitesse des raquettes au clavier (unités par seconde).
  static const double paddleSpeed = 1100;

  static const double ballRadius = 20;
  static const double ballStartSpeed = 700;
  static const double ballMaxSpeed = 1800;

  /// La balle accélère de 5 % à chaque coup de raquette.
  static const double ballSpeedUp = 1.05;

  static const double maxServeAngle = pi / 6;
  static const double maxBounceAngle = pi * 0.3;

  /// Attente avant chaque service (secondes).
  static const double serveDelay = 1;

  static const int winningScore = 7;

  /// Vitesse de l'ordinateur, par rapport à celle d'un joueur au clavier.
  static const double computerSpeed = 0.6;

  /// Erreur maximale quand l'ordinateur vise. Au-delà d'environ 130 (une
  /// demi-raquette et le rayon de la balle), il rate.
  static const double computerAimError = 160;

  /// Distance à partir de laquelle l'ordinateur ralentit.
  static const double computerSlowDistance = 40;

  /// La logique avance toujours par pas de 1/120 s.
  static const double fixedStep = 1 / 120;

  /// Durée maximale prise en compte pour une image, pour éviter un bond
  /// de la balle si l'application se fige un instant.
  static const double maxFrameTime = 0.1;
}
