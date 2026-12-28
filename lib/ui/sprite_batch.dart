import 'dart:typed_data';
import 'dart:ui';

/// Dessine tous les sprites en un seul appel, sans créer d'objet.
///
/// Les tableaux sont créés une fois, à la bonne taille, puis on change
/// seulement leurs valeurs à chaque image : le ramasse-miettes n'a rien à
/// nettoyer pendant la partie.
class SpriteBatch {
  SpriteBatch(this.atlas, List<Rect> sprites)
    : _sources = List.unmodifiable(sprites),
      transforms = Float32List(sprites.length * 4),
      _rects = Float32List(sprites.length * 4),
      colors = Int32List(sprites.length) {
    // La zone de l'atlas utilisée par chaque sprite ne change jamais.
    for (final (i, rect) in sprites.indexed) {
      _rects[i * 4] = rect.left;
      _rects[i * 4 + 1] = rect.top;
      _rects[i * 4 + 2] = rect.right;
      _rects[i * 4 + 3] = rect.bottom;
    }
  }

  final Image atlas;
  final List<Rect> _sources;
  final Float32List _rects;

  /// Quatre nombres par sprite : échelle × cosinus et échelle × sinus de
  /// l'angle, puis position du coin en haut à gauche.
  final Float32List transforms;

  /// Une couleur par sprite, au format 0xAARRGGBB.
  final Int32List colors;

  final Paint _paint = Paint()..filterQuality = FilterQuality.medium;

  /// Place le sprite [index], centré sur ([x], [y]). Une échelle de 0 le
  /// cache.
  void place(int index, double x, double y, double scale) {
    final source = _sources[index];
    final i = index * 4;
    transforms[i] = scale;
    transforms[i + 1] = 0; // Pas de rotation.
    transforms[i + 2] = x - source.width / 2 * scale;
    transforms[i + 3] = y - source.height / 2 * scale;
  }

  void draw(Canvas canvas) {
    // `modulate` multiplie le gris du dessin par la couleur voulue.
    canvas.drawRawAtlas(
      atlas,
      transforms,
      _rects,
      colors,
      BlendMode.modulate,
      null,
      _paint,
    );
  }
}
