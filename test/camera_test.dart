import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/game/game_config.dart';
import 'package:pong_duel/ui/camera.dart';

const Size screen = Size(450, 800);

/// Position à l'écran d'un point du monde, avec la vraie matrice du canvas.
Offset worldToScreen(Camera camera, Offset point, {bool isFlipped = false}) {
  final canvas = Canvas(PictureRecorder());
  camera.applyTo(canvas, screen, isFlipped: isFlipped);
  final matrix = Matrix4.fromFloat64List(canvas.getTransform());
  return MatrixUtils.transformPoint(matrix, point);
}

void main() {
  test('le tactile reste précis quand la caméra bouge', () {
    final camera = Camera()..shake();
    for (var i = 0; i < 30; i++) {
      camera.update(1 / 60, 850, 300);
      for (final isFlipped in [false, true]) {
        final onScreen = worldToScreen(
          camera,
          const Offset(300, 1500),
          isFlipped: isFlipped,
        );
        final world = camera.screenToWorldX(
          onScreen.dx / screen.width,
          isFlipped: isFlipped,
        );
        expect(world, closeTo(300, 0.01));
      }
    }
  });

  test('le terrain reste toujours entièrement visible', () {
    const corner = Offset(GameConfig.worldWidth, GameConfig.worldHeight);
    for (final ball in [Offset.zero, corner]) {
      final camera = Camera();
      for (var i = 0; i < 300; i++) {
        if (i % 30 == 0) camera.shake();
        camera.update(1 / 60, ball.dx, ball.dy);
        final topLeft = worldToScreen(camera, Offset.zero);
        final bottomRight = worldToScreen(camera, corner);
        expect(topLeft.dx, greaterThanOrEqualTo(0));
        expect(topLeft.dy, greaterThanOrEqualTo(0));
        expect(bottomRight.dx, lessThanOrEqualTo(screen.width));
        expect(bottomRight.dy, lessThanOrEqualTo(screen.height));
      }
    }
  });

  test('la caméra suit la balle de la même façon à 60 et à 120 FPS', () {
    final slow = Camera();
    final fast = Camera();
    for (var i = 0; i < 30; i++) {
      slow.update(1 / 60, 900, 0);
    }
    for (var i = 0; i < 60; i++) {
      fast.update(1 / 120, 900, 0);
    }
    expect(slow.offsetX, greaterThan(0));
    expect(slow.offsetY, lessThan(0));
    expect(slow.offsetX, closeTo(fast.offsetX, 0.001));
  });

  test('le tremblement s\'arrête', () {
    final camera = Camera()..shake();
    camera.update(0.1, 450, 800);
    expect(camera.offsetX.abs(), greaterThan(1));
    camera.update(1, 450, 800);
    expect(camera.offsetX, 0);
  });
}
