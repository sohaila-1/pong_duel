import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/game/game_event.dart';
import 'package:pong_duel/game/game_phase.dart';
import 'package:pong_duel/game/pong_engine.dart';

void main() {
  late PongEngine engine;
  late GameEventDetector detector;

  setUp(() {
    engine = PongEngine()
      ..phase = const Playing()
      ..ballVx = 100
      ..ballVy = 500;
    detector = GameEventDetector()..detect(engine);
  });

  test('aucun événement si la balle continue tout droit', () {
    expect(detector.detect(engine), isNull);
  });

  test('rebond sur un mur', () {
    engine.ballVx = -100;
    expect(detector.detect(engine), isA<WallBounce>());
  });

  test('rebond sur la raquette du bas', () {
    engine.ballVy = -500;
    final event = detector.detect(engine);
    expect((event as PaddleHit).side, PlayerSide.bottom);
  });

  test('un point est signalé une seule fois', () {
    engine
      ..topScore = 1
      ..ballVy = -500;
    final event = detector.detect(engine);
    expect((event as PointScored).side, PlayerSide.top);
    expect(detector.detect(engine), isNull);
  });

  test('victoire', () {
    engine
      ..bottomScore = 7
      ..phase = const GameOver(PlayerSide.bottom);
    final event = detector.detect(engine);
    expect((event as GameWon).side, PlayerSide.bottom);
  });

  test('une nouvelle partie ne déclenche rien', () {
    engine.phase = const GameOver(PlayerSide.top);
    detector.detect(engine);
    engine
      ..phase = const Playing()
      ..ballVy = -500;
    expect(detector.detect(engine), isNull);
  });
}
