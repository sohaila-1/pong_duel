import 'package:flutter/services.dart';

import '../game/game_phase.dart';

/// Traduit le clavier en commandes de jeu.
///
/// Q et D dirigent le joueur du haut, les flèches celui du bas.
class KeyboardInput {
  KeyboardInput({required this.onMove, required this.onPause});

  /// Direction demandée : -1 (gauche), 0 (arrêt) ou 1 (droite).
  final void Function(PlayerSide player, double direction) onMove;

  /// Touche Échap.
  final void Function() onPause;

  /// Direction en cours pour chaque joueur.
  final Map<PlayerSide, double> _directions = {};

  /// Traite une touche, et indique si elle sert au jeu.
  ///
  /// Si cet appareil ne contrôle que [localSide], toutes les touches lui
  /// sont destinées.
  bool handle(KeyEvent event, {PlayerSide? localSide}) {
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) onPause();
      return true;
    }

    // keyA désigne l'emplacement de la touche : c'est « Q » en AZERTY.
    final (PlayerSide, double)? command = switch (event.physicalKey) {
      PhysicalKeyboardKey.keyA => (PlayerSide.top, -1.0),
      PhysicalKeyboardKey.keyD => (PlayerSide.top, 1.0),
      PhysicalKeyboardKey.arrowLeft => (PlayerSide.bottom, -1.0),
      PhysicalKeyboardKey.arrowRight => (PlayerSide.bottom, 1.0),
      _ => null,
    };
    if (command == null) return false;

    final (keySide, direction) = command;
    final player = localSide ?? keySide;
    if (event is! KeyUpEvent) {
      _move(player, direction);
    } else if (_directions[player] == direction) {
      // On s'arrête, sauf si la touche opposée a pris le relais.
      _move(player, 0);
    }
    return true;
  }

  void _move(PlayerSide player, double direction) {
    _directions[player] = direction;
    onMove(player, direction);
  }
}
