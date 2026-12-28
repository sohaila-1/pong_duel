import 'dart:math';
import 'dart:ui';

import '../game/game_config.dart';

/// Caméra du terrain : elle suit légèrement la balle et tremble quand un
/// point est marqué.
///
/// Elle ne change que l'affichage : le moteur ne la connaît pas.
class Camera {
  static const double _centerX = GameConfig.worldWidth / 2;
  static const double _centerY = GameConfig.worldHeight / 2;

  /// Marge visible à gauche et à droite du terrain, en unités monde. Elle est
  /// égale au plus grand décalage possible : le terrain reste donc toujours
  /// entièrement visible.
  static const double _margin = _maxFollow + _shakeStrength;
  static const double _zoom =
      GameConfig.worldWidth / (GameConfig.worldWidth + 2 * _margin);

  /// Décalage quand la balle est au bord du terrain.
  static const double _maxFollow = 18;

  /// Plus cette valeur est grande, plus la caméra rattrape vite la balle.
  static const double _followSpeed = 4;

  static const double _shakeStrength = 12;
  static const double _shakeDuration = 0.4;

  double _followX = 0;
  double _followY = 0;
  double _shakeTime = 0;

  /// Décalage de la caméra par rapport au centre du terrain.
  double get offsetX => _followX + _shake(70);
  double get offsetY => _followY + _shake(90);

  /// Oscillation qui s'amortit jusqu'à 0.
  double _shake(double frequency) =>
      _shakeStrength *
      (_shakeTime / _shakeDuration) *
      sin(_shakeTime * frequency);

  void shake() => _shakeTime = _shakeDuration;

  void reset() {
    _followX = 0;
    _followY = 0;
    _shakeTime = 0;
  }

  void update(double dt, double ballX, double ballY) {
    final targetX = (ballX - _centerX) / _centerX * _maxFollow;
    final targetY = (ballY - _centerY) / _centerY * _maxFollow;
    // On parcourt une part du chemin restant. L'exponentielle donne le même
    // mouvement à 60 et à 120 FPS.
    final part = 1 - exp(-_followSpeed * dt);
    _followX += (targetX - _followX) * part;
    _followY += (targetY - _followY) * part;
    _shakeTime = max(0, _shakeTime - dt);
  }

  /// Monde -> écran : règle le canvas pour dessiner en unités monde.
  void applyTo(Canvas canvas, Size size, {required bool isFlipped}) {
    canvas.scale(
      size.width / GameConfig.worldWidth,
      size.height / GameConfig.worldHeight,
    );
    canvas.translate(_centerX, _centerY);
    // Demi-tour : le joueur en ligne du haut voit sa raquette en bas.
    final zoom = isFlipped ? -_zoom : _zoom;
    canvas.scale(zoom, zoom);
    canvas.translate(-_centerX - offsetX, -_centerY - offsetY);
  }

  /// Écran -> monde : le calcul inverse de [applyTo], pour le tactile.
  ///
  /// [screenX] va de 0 (bord gauche de l'écran) à 1 (bord droit).
  double screenToWorldX(double screenX, {required bool isFlipped}) {
    final fromCenter = screenX * GameConfig.worldWidth - _centerX;
    final zoom = isFlipped ? -_zoom : _zoom;
    return _centerX + offsetX + fromCenter / zoom;
  }
}
