import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../game/game_config.dart';
import '../game/game_controller.dart';
import '../game/pong_engine.dart';
import 'sparks.dart';
import 'sprite_atlas.dart';
import 'sprite_batch.dart';

/// Dessine l'état du moteur, sans jamais le modifier.
class PongPainter extends CustomPainter {
  PongPainter({
    required this.controller,
    required this.sparks,
    required this.atlas,
    required this.colors,
  }) : _background = Paint()..color = colors.surfaceContainerHighest,
       _line = Paint()
         ..color = colors.outlineVariant
         ..strokeWidth = 6,
       _sparkColor = colors.primary.toARGB32() & 0x00FFFFFF,
       _sprites = SpriteBatch(atlas, [
         for (var i = 0; i < Sparks.count; i++) SpriteAtlas.spark,
         SpriteAtlas.paddle,
         SpriteAtlas.paddle,
         SpriteAtlas.ball,
       ]),
       super(repaint: controller) {
    _sprites.colors[_top] = colors.tertiary.toARGB32();
    _sprites.colors[_bottom] = colors.primary.toARGB32();
    _sprites.colors[_ball] = colors.onSurface.toARGB32();
  }

  final GameController controller;
  final Sparks sparks;
  final ui.Image atlas;
  final ColorScheme colors;

  // Tout est créé une seule fois ici, pas à chaque image.
  final Paint _background;
  final Paint _line;
  final int _sparkColor;
  final SpriteBatch _sprites;

  // Place de chaque sprite : les étincelles d'abord, donc derrière le reste.
  static const int _top = Sparks.count;
  static const int _bottom = Sparks.count + 1;
  static const int _ball = Sparks.count + 2;

  static const Rect _field = Rect.fromLTWH(
    0,
    0,
    GameConfig.worldWidth,
    GameConfig.worldHeight,
  );
  static const Offset _lineStart = Offset(0, GameConfig.worldHeight / 2);
  static const Offset _lineEnd = Offset(
    GameConfig.worldWidth,
    GameConfig.worldHeight / 2,
  );

  @override
  void paint(Canvas canvas, Size size) {
    // Passage des unités monde (900 x 1600) aux pixels de l'écran.
    canvas.scale(
      size.width / GameConfig.worldWidth,
      size.height / GameConfig.worldHeight,
    );
    canvas.clipRect(_field);

    if (controller.isFlipped) {
      // Demi-tour : le joueur en ligne du haut voit sa raquette en bas.
      canvas.translate(GameConfig.worldWidth, GameConfig.worldHeight);
      canvas.scale(-1, -1);
    }

    canvas.drawRect(_field, _background);
    canvas.drawLine(_lineStart, _lineEnd, _line);
    _placeSprites();
    _sprites.draw(canvas);
  }

  void _placeSprites() {
    const scale = SpriteAtlas.unitsPerPixel;
    for (var i = 0; i < Sparks.count; i++) {
      // Une étincelle rétrécit et devient transparente en s'éteignant.
      final strength = sparks.strength(i);
      _sprites.place(i, sparks.x(i), sparks.y(i), strength * scale);
      _sprites.colors[i] = (strength * 255).round() << 24 | _sparkColor;
    }
    final engine = controller.engine;
    _sprites
      ..place(_top, engine.topPaddleX, PongEngine.topPaddleY, scale)
      ..place(_bottom, engine.bottomPaddleX, PongEngine.bottomPaddleY, scale)
      ..place(_ball, engine.ballX, engine.ballY, scale);
  }

  @override
  bool shouldRepaint(PongPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.sparks != sparks ||
      oldDelegate.atlas != atlas ||
      oldDelegate.colors != colors;
}
