import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Image unique qui contient tous les dessins du jeu. Chargée une fois dans
/// `main`, avant le premier affichage.
final spriteAtlasProvider = Provider<ui.Image>(
  (ref) => throw UnimplementedError('À fournir dans ProviderScope'),
);

/// Emplacement de chaque dessin dans l'atlas, en pixels.
///
/// Les dessins sont en blanc et gris : on les colore au moment de les
/// afficher, pour suivre le thème clair ou sombre.
abstract final class SpriteAtlas {
  static const Rect paddle = Rect.fromLTWH(4, 4, 440, 64);
  static const Rect ball = Rect.fromLTWH(4, 76, 80, 80);
  static const Rect spark = Rect.fromLTWH(92, 76, 32, 32);

  /// Il y a 2 pixels d'image pour une unité monde, pour rester net sur les
  /// écrans de téléphone.
  static const double unitsPerPixel = 0.5;

  static Future<ui.Image> load() async {
    final data = await rootBundle.load('assets/images/atlas.png');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }
}
