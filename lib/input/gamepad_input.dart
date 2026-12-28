import 'dart:async';

import 'package:gamepads/gamepads.dart';

import '../game/game_phase.dart';

/// Traduit les manettes en commandes de jeu.
///
/// La première manette utilisée contrôle le joueur du bas, la deuxième celui
/// du haut.
class GamepadInput {
  GamepadInput({
    required this.onMove,
    required this.onStart,
    Stream<NormalizedGamepadEvent>? events,
  }) {
    _subscription = (events ?? Gamepads.normalizedEvents).listen(_onEvent);
  }

  /// Direction demandée, de -1 (gauche) à 1 (droite).
  final void Function(PlayerSide player, double direction) onMove;

  /// Bouton Start.
  final void Function() onStart;

  /// En dessous de cette valeur, le stick est considéré au repos.
  static const double _deadZone = 0.2;

  late final StreamSubscription<NormalizedGamepadEvent> _subscription;
  final List<String> _gamepadIds = [];

  void _onEvent(NormalizedGamepadEvent event) {
    final player = _playerOf(event.gamepadId);
    if (player == null) return;

    if (event.axis == GamepadAxis.leftStickX) {
      onMove(player, event.value.abs() < _deadZone ? 0 : event.value);
      return;
    }
    switch (event.button) {
      case GamepadButton.dpadLeft:
        onMove(player, -event.value);
      case GamepadButton.dpadRight:
        onMove(player, event.value);
      case GamepadButton.start when event.value == 1:
        onStart();
      default:
        break;
    }
  }

  PlayerSide? _playerOf(String gamepadId) {
    if (!_gamepadIds.contains(gamepadId)) _gamepadIds.add(gamepadId);
    return switch (_gamepadIds.indexOf(gamepadId)) {
      0 => PlayerSide.bottom,
      1 => PlayerSide.top,
      _ => null,
    };
  }

  void dispose() => _subscription.cancel();
}
