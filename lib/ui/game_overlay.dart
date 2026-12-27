import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../game/game_phase.dart';

/// Menus affichés par-dessus le terrain, selon l'état de la partie.
class GameOverlay extends StatelessWidget {
  const GameOverlay({
    super.key,
    required this.phase,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onMenu,
  });

  final ValueListenable<GamePhase> phase;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: phase,
      builder: (context, value, _) => switch (value) {
        Menu() => _Panel(
            title: 'Pong Duel',
            actions: [(label: 'Jouer', onPressed: onStart)],
          ),
        Playing() => Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Pause',
              icon: const Icon(Icons.pause),
              onPressed: onPause,
            ),
          ),
        Paused() => _Panel(
            title: 'Pause',
            actions: [
              (label: 'Reprendre', onPressed: onResume),
              (label: 'Menu', onPressed: onMenu),
            ],
          ),
        GameOver(:final winner) => _Panel(
            title: winner == PlayerSide.top
                ? 'Le joueur du haut gagne !'
                : 'Le joueur du bas gagne !',
            actions: [
              (label: 'Rejouer', onPressed: onStart),
              (label: 'Menu', onPressed: onMenu),
            ],
          ),
      },
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.actions});

  final String title;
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
