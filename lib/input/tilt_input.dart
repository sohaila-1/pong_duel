import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Traduit l'inclinaison du téléphone en commandes de jeu.
///
/// L'accéléromètre mesure la gravité (9,81 m/s²). Téléphone droit, elle est
/// nulle sur l'axe X, celui de la largeur. Plus on penche le téléphone sur le
/// côté, plus sa part sur cet axe augmente : on s'en sert comme d'un stick.
class TiltInput {
  TiltInput({required this.onMove, Stream<AccelerometerEvent>? events}) {
    _subscription =
        (events ??
                accelerometerEventStream(
                  samplingPeriod: SensorInterval.gameInterval,
                ))
            // Sans capteur, le jeu reste jouable avec les autres commandes.
            .listen(_onEvent, onError: (Object _) {});
  }

  /// Seuls les téléphones et les tablettes proposent cette commande.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Direction demandée, de -1 (gauche) à 1 (droite).
  final void Function(double direction) onMove;

  /// Gravité sur l'axe X pour aller à pleine vitesse : environ 30°.
  static const double _fullTilt = 4.9;

  /// En dessous de cette valeur, le téléphone est considéré droit.
  static const double _deadZone = 0.1;

  late final StreamSubscription<AccelerometerEvent> _subscription;
  double _direction = 0;

  void _onEvent(AccelerometerEvent event) {
    // Penché à droite, le capteur donne une valeur négative.
    final tilt = (-event.x / _fullTilt).clamp(-1.0, 1.0);
    final direction = tilt.abs() < _deadZone ? 0.0 : tilt;

    // Tant que le téléphone reste droit, on ne dit rien : sinon on
    // arrêterait sans cesse le clavier et la manette.
    if (direction == 0 && _direction == 0) return;
    _direction = direction;
    onMove(direction);
  }

  void dispose() => _subscription.cancel();
}
