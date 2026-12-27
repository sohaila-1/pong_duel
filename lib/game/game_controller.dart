import 'package:flutter/foundation.dart';

import 'game_phase.dart';
import 'pong_engine.dart';

/// Fait le lien entre le moteur et l'interface.
///
/// - Le contrôleur lui-même prévient le dessin, à chaque image.
/// - [phase] et [score] préviennent les widgets, seulement s'ils changent.
class GameController extends ChangeNotifier {
  GameController({PongEngine? engine}) : engine = engine ?? PongEngine();

  final PongEngine engine;

  final ValueNotifier<GamePhase> phase = ValueNotifier(const Menu());
  final ValueNotifier<({int top, int bottom})> score =
      ValueNotifier((top: 0, bottom: 0));

  void tick(double dt) {
    if (engine.phase is! Playing) return;
    engine.update(dt);
    _sync();
  }

  void start() {
    engine.start();
    _sync();
  }

  void pause() {
    engine.pause();
    _sync();
  }

  void resume() {
    engine.resume();
    _sync();
  }

  void backToMenu() {
    engine.backToMenu();
    _sync();
  }

  void _sync() {
    phase.value = engine.phase;
    if (score.value.top != engine.topScore ||
        score.value.bottom != engine.bottomScore) {
      score.value = (top: engine.topScore, bottom: engine.bottomScore);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    phase.dispose();
    score.dispose();
    super.dispose();
  }
}
