import 'package:flutter/material.dart';

import '../game/game_config.dart';
import '../game/game_controller.dart';
import '../game/pong_engine.dart';

/// Dessine l'état du moteur, sans jamais le modifier.
class PongPainter extends CustomPainter {
  PongPainter({
    required this.controller,
    required this.colors,
  })  : _background = Paint()..color = colors.surfaceContainerHighest,
        _line = Paint()
          ..color = colors.outlineVariant
          ..strokeWidth = 6,
        _top = Paint()..color = colors.tertiary,
        _bottom = Paint()..color = colors.primary,
        _ball = Paint()..color = colors.onSurface,
        super(repaint: controller);

  final GameController controller;
  final ColorScheme colors;

  // Les Paint sont créés une seule fois, pas à chaque image.
  final Paint _background;
  final Paint _line;
  final Paint _top;
  final Paint _bottom;
  final Paint _ball;

  static const Rect _field =
      Rect.fromLTWH(0, 0, GameConfig.worldWidth, GameConfig.worldHeight);

  @override
  void paint(Canvas canvas, Size size) {
    // Passage des unités monde (900 x 1600) aux pixels de l'écran.
    canvas.clipRect(Offset.zero & size);
    canvas.scale(
      size.width / GameConfig.worldWidth,
      size.height / GameConfig.worldHeight,
    );

    if (controller.isFlipped) {
      // Demi-tour : le joueur en ligne du haut voit sa raquette en bas.
      canvas.translate(GameConfig.worldWidth, GameConfig.worldHeight);
      canvas.scale(-1, -1);
    }

    final engine = controller.engine;
    canvas.drawRect(_field, _background);
    canvas.drawLine(_field.centerLeft, _field.centerRight, _line);
    _drawPaddle(canvas, engine.topPaddleX, PongEngine.topPaddleY, _top);
    _drawPaddle(
      canvas,
      engine.bottomPaddleX,
      PongEngine.bottomPaddleY,
      _bottom,
    );
    canvas.drawCircle(
      Offset(engine.ballX, engine.ballY),
      GameConfig.ballRadius,
      _ball,
    );
  }

  void _drawPaddle(Canvas canvas, double x, double y, Paint paint) {
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(x, y),
        width: GameConfig.paddleWidth,
        height: GameConfig.paddleHeight,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(PongPainter oldDelegate) =>
      oldDelegate.controller != controller || oldDelegate.colors != colors;
}
