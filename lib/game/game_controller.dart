import 'package:flutter/foundation.dart';

import 'game_phase.dart';
import 'pong_engine.dart';

/// Fait le lien entre le moteur et l'interface, pour une partie locale.
///
/// - Le contrôleur lui-même prévient le dessin, à chaque image.
/// - [phase] et [score] préviennent les widgets, seulement s'ils changent.
class GameController extends ChangeNotifier {
  GameController({PongEngine? engine}) : engine = engine ?? PongEngine();

  final PongEngine engine;

  final ValueNotifier<GamePhase> phase = ValueNotifier(const Menu());
  final ValueNotifier<({int top, int bottom})> score =
      ValueNotifier((top: 0, bottom: 0));

  /// Raquette contrôlée par cet appareil, ou `null` s'il contrôle les deux.
  PlayerSide? get localSide => null;

  /// En ligne, le joueur du haut voit le terrain retourné : chacun a donc
  /// sa raquette en bas de son écran.
  bool get isFlipped => localSide == PlayerSide.top;

  bool get canPause => true;

  void tick(double dt) {
    if (engine.phase is! Playing) return;
    engine.update(dt);
    sync();
  }

  void start() {
    engine.start();
    sync();
  }

  void pause() {
    engine.pause();
    sync();
  }

  void resume() {
    engine.resume();
    sync();
  }

  /// Transmet l'état du moteur à l'interface.
  @protected
  void sync() {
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
