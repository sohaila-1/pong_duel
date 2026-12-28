import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_phase.dart';
import '../l10n/app_localizations.dart';
import '../state/game_providers.dart';

/// Menus affichés par-dessus le terrain, selon l'état de la partie.
class GameOverlay extends ConsumerWidget {
  const GameOverlay({
    super.key,
    required this.session,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onQuit,
  });

  final GameSession session;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (phase, localSide) = ref.watch(
      hudProvider(session).select((hud) => (hud.phase, hud.localSide)),
    );
    final texts = AppLocalizations.of(context);
    final quit = (label: texts.quit, onPressed: onQuit);
    return switch (phase) {
      Menu() => const SizedBox.shrink(),
      Playing() => _buildCornerButton(texts, isOnline: session.isOnline),
      Paused() => _Panel(
        title: texts.pause,
        actions: [(label: texts.resume, onPressed: onResume), quit],
      ),
      GameOver(:final winner) => _Panel(
        title: _resultText(texts, winner, localSide),
        actions: [(label: texts.playAgain, onPressed: onStart), quit],
      ),
      Connecting() => _Panel(
        title: texts.connecting,
        isLoading: true,
        actions: [quit],
      ),
      WaitingOpponent() => _Panel(
        title: texts.waitingOpponent,
        isLoading: true,
        actions: [quit],
      ),
      OpponentLost() => _Panel(
        title: texts.opponentLost,
        isLoading: true,
        actions: [quit],
      ),
      ServerFull() => _Panel(title: texts.serverFull, actions: [quit]),
    };
  }

  /// Pause sur cet appareil, bouton quitter en ligne.
  Widget _buildCornerButton(AppLocalizations texts, {required bool isOnline}) {
    return Align(
      alignment: Alignment.centerRight,
      child: IconButton(
        tooltip: isOnline ? texts.quit : texts.pause,
        icon: Icon(isOnline ? Icons.close : Icons.pause),
        onPressed: isOnline ? onQuit : onPause,
      ),
    );
  }

  String _resultText(
    AppLocalizations texts,
    PlayerSide winner,
    PlayerSide? localSide,
  ) {
    if (localSide != null) {
      return winner == localSide ? texts.youWin : texts.youLose;
    }
    return winner == PlayerSide.top
        ? texts.topPlayerWins
        : texts.bottomPlayerWins;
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
