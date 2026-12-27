import 'package:flutter/material.dart';

import '../game/game_controller.dart';

/// Affiche les deux scores. Reconstruit uniquement quand le score ou l'état
/// de la partie change.
class ScoreView extends StatelessWidget {
  const ScoreView({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displayMedium;
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: Listenable.merge([controller.score, controller.phase]),
        builder: (context, _) {
          final (:top, :bottom) = controller.score.value;
          final flipped = controller.isFlipped;
          return Stack(
            children: [
              Align(
                alignment: const Alignment(-0.85, -0.15),
                // Sur un écran partagé, le score du haut est retourné pour
                // le joueur assis en face.
                child: RotatedBox(
                  quarterTurns: controller.localSide == null ? 2 : 0,
                  child: Text('${flipped ? bottom : top}', style: style),
                ),
              ),
              Align(
                alignment: const Alignment(-0.85, 0.15),
                child: Text('${flipped ? top : bottom}', style: style),
              ),
            ],
          );
        },
      ),
    );
  }
}
