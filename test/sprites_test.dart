import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/ui/sparks.dart';
import 'package:pong_duel/ui/sprite_atlas.dart';
import 'package:pong_duel/ui/sprite_batch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chaque dessin tient dans l\'atlas', () async {
    final atlas = await SpriteAtlas.load();
    final image = Rect.fromLTWH(
      0,
      0,
      atlas.width.toDouble(),
      atlas.height.toDouble(),
    );
    for (final sprite in [
      SpriteAtlas.paddle,
      SpriteAtlas.ball,
      SpriteAtlas.spark,
    ]) {
      expect(image.intersect(sprite), sprite);
    }
  });

  test('un sprite est centré sur la position demandée', () async {
    final batch = SpriteBatch(await SpriteAtlas.load(), [SpriteAtlas.ball])
      ..place(0, 450, 800, 0.5);
    // Balle de 80 pixels à l'échelle 0,5 : 20 unités de chaque côté.
    expect(batch.transforms, [0.5, 0, 430, 780]);
  });

  test('les étincelles partent du bon côté puis s\'éteignent', () {
    final sparks = Sparks(random: Random(1))..burst(100, 200, -1);
    expect(sparks.strength(0), closeTo(1, 0.001));
    sparks.update(0.1);
    expect(sparks.y(0), lessThan(200));
    expect(sparks.strength(0), closeTo(0.75, 0.001));
    sparks.update(1);
    for (var i = 0; i < Sparks.count; i++) {
      expect(sparks.strength(i), 0);
    }
  });

  test('beaucoup de rebonds réutilisent les mêmes étincelles', () {
    final sparks = Sparks(random: Random(1));
    for (var i = 0; i < 20; i++) {
      sparks.burst(100, 200, 1);
    }
    expect(sparks.strength(Sparks.count - 1), closeTo(1, 0.001));
    sparks.clear();
    expect(sparks.strength(0), 0);
  });
}
