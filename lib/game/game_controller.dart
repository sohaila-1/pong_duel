import 'dart:async';

import 'package:flutter/foundation.dart';

import 'game_event.dart';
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
  final ValueNotifier<({int top, int bottom})> score = ValueNotifier((
    top: 0,
    bottom: 0,
  ));

  final GameEventDetector _detector = GameEventDetector();
  final StreamController<GameEvent> _events = StreamController.broadcast();

  /// Rebonds, points et victoires, pour les sons et les vibrations.
  Stream<GameEvent> get events => _events.stream;

  /// Raquette contrôlée par cet appareil, ou `null` s'il contrôle les deux.
  PlayerSide? get localSide => null;

  /// En ligne, le joueur du haut voit le terrain retourné : chacun a donc
  /// sa raquette en bas de son écran.
  bool get isFlipped => localSide == PlayerSide.top;

  /// Dirige une raquette : -1 vers la gauche de l'écran, 1 vers la droite.
  void steer(PlayerSide player, double direction) {
    if (engine.phase is! Playing) return;
    final worldDirection = isFlipped ? -direction : direction;
    // En ligne, toutes les commandes vont à la raquette de cet appareil.
    if ((localSide ?? player) == PlayerSide.top) {
      engine.topDirection = worldDirection;
    } else {
      engine.bottomDirection = worldDirection;
    }
  }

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
    final event = _detector.detect(engine);
    if (event != null) _events.add(event);
    notifyListeners();
  }

  @override
  void dispose() {
    _events.close();
    phase.dispose();
    score.dispose();
    super.dispose();
  }
}
