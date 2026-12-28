import 'dart:math';
import 'dart:typed_data';

/// Étincelles projetées quand une raquette touche la balle.
///
/// Purement visuel : le moteur ne les connaît pas. Leur nombre est fixe, et
/// les anciennes sont réutilisées, pour ne rien créer pendant la partie.
class Sparks {
  Sparks({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int count = 32;
  static const int _perBurst = 12;

  /// Durée de vie, en secondes.
  static const double _lifetime = 0.4;
  static const double _minSpeed = 200;
  static const double _maxSpeed = 700;

  final Float32List _x = Float32List(count);
  final Float32List _y = Float32List(count);
  final Float32List _vx = Float32List(count);
  final Float32List _vy = Float32List(count);
  final Float32List _timeLeft = Float32List(count);
  int _next = 0;

  double x(int i) => _x[i];
  double y(int i) => _y[i];

  /// De 1 (vient d'apparaître) à 0 (éteinte).
  double strength(int i) => _timeLeft[i] / _lifetime;

  /// Lance des étincelles depuis un point. [directionY] : 1 vers le bas,
  /// -1 vers le haut.
  void burst(double x, double y, double directionY) {
    for (var n = 0; n < _perBurst; n++) {
      final i = _next;
      _next = (_next + 1) % count;
      final angle = (_random.nextDouble() - 0.5) * pi;
      final speed = _minSpeed + _random.nextDouble() * (_maxSpeed - _minSpeed);
      _x[i] = x;
      _y[i] = y;
      _vx[i] = sin(angle) * speed;
      _vy[i] = cos(angle) * speed * directionY;
      _timeLeft[i] = _lifetime;
    }
  }

  void update(double dt) {
    for (var i = 0; i < count; i++) {
      if (_timeLeft[i] <= 0) continue;
      _timeLeft[i] = max(0, _timeLeft[i] - dt);
      _x[i] += _vx[i] * dt;
      _y[i] += _vy[i] * dt;
    }
  }

  void clear() => _timeLeft.fillRange(0, count, 0);
}
