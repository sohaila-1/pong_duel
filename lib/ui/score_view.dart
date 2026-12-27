import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Affiche les deux scores. Reconstruit uniquement quand un score change.
class ScoreView extends StatelessWidget {
  const ScoreView({super.key, required this.score});

  final ValueListenable<({int top, int bottom})> score;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displayMedium;
    return IgnorePointer(
      child: ValueListenableBuilder(
        valueListenable: score,
        builder: (context, value, _) => Stack(
          children: [
            Align(
              alignment: const Alignment(-0.85, -0.15),
              // Retourné pour le joueur assis en face.
              child: RotatedBox(
                quarterTurns: 2,
                child: Text('${value.top}', style: style),
              ),
            ),
            Align(
              alignment: const Alignment(-0.85, 0.15),
              child: Text('${value.bottom}', style: style),
            ),
          ],
        ),
      ),
    );
  }
}
