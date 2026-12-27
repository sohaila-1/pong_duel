import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../game/game_phase.dart';

/// Menus affichés par-dessus le terrain, selon l'état de la partie.
class GameOverlay extends StatelessWidget {
  const GameOverlay({
    super.key,
    required this.controller,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onQuit,
  });

  final GameController controller;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final quit = (label: 'Quitter', onPressed: onQuit);
    return ValueListenableBuilder(
      valueListenable: controller.phase,
      builder: (context, phase, _) => switch (phase) {
        Menu() => const SizedBox.shrink(),
        Playing() => _buildCornerButton(),
        Paused() => _Panel(
            title: 'Pause',
            actions: [(label: 'Reprendre', onPressed: onResume), quit],
          ),
        GameOver(:final winner) => _Panel(
            title: _resultText(winner),
            actions: [(label: 'Rejouer', onPressed: onStart), quit],
          ),
        Connecting() => _Panel(
            title: 'Connexion au serveur…',
            isLoading: true,
            actions: [quit],
          ),
        WaitingOpponent() => _Panel(
            title: "En attente d'un adversaire…",
            isLoading: true,
            actions: [quit],
          ),
        OpponentLost() => _Panel(
            title: 'Adversaire déconnecté, on l\'attend…',
            isLoading: true,
            actions: [quit],
          ),
        ServerFull() => _Panel(
            title: 'Il y a déjà deux joueurs sur ce serveur.',
            actions: [quit],
          ),
      },
    );
  }

  /// Pause en local, bouton quitter en ligne.
  Widget _buildCornerButton() {
    final canPause = controller.canPause;
    return Align(
      alignment: Alignment.centerRight,
      child: IconButton(
        tooltip: canPause ? 'Pause' : 'Quitter',
        icon: Icon(canPause ? Icons.pause : Icons.close),
        onPressed: canPause ? onPause : onQuit,
      ),
    );
  }

  String _resultText(PlayerSide winner) {
    final localSide = controller.localSide;
    if (localSide != null) {
      return winner == localSide ? 'Tu as gagné !' : 'Tu as perdu…';
    }
    return winner == PlayerSide.top
        ? 'Le joueur du haut gagne !'
        : 'Le joueur du bas gagne !';
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.actions,
    this.isLoading = false,
  });

  final String title;
  final bool isLoading;
  final List<({String label, VoidCallback onPressed})> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface.withAlpha(220),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),
            for (final action in actions)
              Padding(
                padding: const EdgeInsets.all(8),
                child: FilledButton(
                  onPressed: action.onPressed,
                  child: Text(action.label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
