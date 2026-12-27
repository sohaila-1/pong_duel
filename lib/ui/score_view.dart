import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/game_phase.dart';
import '../state/game_providers.dart';

/// Affiche les deux scores. Reconstruit seulement quand l'un d'eux change.
class ScoreView extends ConsumerWidget {
  const ScoreView({super.key, required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (top, bottom, localSide) = ref.watch(
      hudProvider(session)
          .select((hud) => (hud.topScore, hud.bottomScore, hud.localSide)),
    );
    final flipped = localSide == PlayerSide.top;
    final style = Theme.of(context).textTheme.displayMedium;
    return IgnorePointer(
      child: Stack(
        children: [
          Align(
            alignment: const Alignment(-0.85, -0.15),
            // Sur un écran partagé, le score du haut est retourné pour le
            // joueur assis en face.
            child: RotatedBox(
              quarterTurns: localSide == null ? 2 : 0,
              child: Text('${flipped ? bottom : top}', style: style),
            ),
          ),
          Align(
            alignment: const Alignment(-0.85, 0.15),
            child: Text('${flipped ? top : bottom}', style: style),
          ),
        ],
      ),
    );
  }
}
