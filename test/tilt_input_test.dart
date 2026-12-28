import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/input/tilt_input.dart';
import 'package:sensors_plus/sensors_plus.dart';

AccelerometerEvent gravity(double x) =>
    AccelerometerEvent(x, 0, 9.81, DateTime(2026));

void main() {
  late StreamController<AccelerometerEvent> events;
  late TiltInput input;
  final moves = <double>[];

  setUp(() {
    moves.clear();
    events = StreamController(sync: true);
    input = TiltInput(onMove: moves.add, events: events.stream);
  });

  tearDown(() {
    input.dispose();
    events.close();
  });

  test('la raquette va du côté où on penche', () {
    events
      ..add(gravity(-2.45))
      ..add(gravity(2.45));
    expect(moves, [closeTo(0.5, 0.001), closeTo(-0.5, 0.001)]);
  });

  test('la vitesse est limitée quand on penche beaucoup', () {
    events.add(gravity(-9.81));
    expect(moves, [1.0]);
  });

  test('un téléphone presque droit n\'envoie rien', () {
    events
      ..add(gravity(0.2))
      ..add(gravity(-0.3));
    expect(moves, isEmpty);
  });

  test('redresser le téléphone arrête la raquette, une seule fois', () {
    events
      ..add(gravity(-9.81))
      ..add(gravity(0))
      ..add(gravity(0));
    expect(moves, [1.0, 0.0]);
  });

  test('une erreur du capteur ne casse pas le jeu', () {
    events
      ..addError(Exception('pas de capteur'))
      ..add(gravity(-9.81));
    expect(moves, [1.0]);
  });
}
