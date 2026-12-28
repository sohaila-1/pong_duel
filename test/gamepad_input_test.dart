import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamepads/gamepads.dart';
import 'package:pong_duel/game/game_phase.dart';
import 'package:pong_duel/input/gamepad_input.dart';

NormalizedGamepadEvent gamepadEvent(
  String id,
  double value, {
  GamepadAxis? axis,
  GamepadButton? button,
}) => NormalizedGamepadEvent(
  gamepadId: id,
  timestamp: 0,
  value: value,
  axis: axis,
  button: button,
  rawEvent: GamepadEvent(
    gamepadId: id,
    timestamp: 0,
    type: KeyType.analog,
    key: '',
    value: value,
  ),
);

void main() {
  late StreamController<NormalizedGamepadEvent> events;
  late GamepadInput input;
  final moves = <(PlayerSide, double)>[];
  var starts = 0;

  setUp(() {
    moves.clear();
    starts = 0;
    events = StreamController(sync: true);
    input = GamepadInput(
      onMove: (player, direction) => moves.add((player, direction)),
      onStart: () => starts++,
      events: events.stream,
    );
  });

  tearDown(() {
    input.dispose();
    events.close();
  });

  test('chaque manette contrôle un joueur', () {
    events
      ..add(gamepadEvent('a', 0.8, axis: GamepadAxis.leftStickX))
      ..add(gamepadEvent('b', 1, button: GamepadButton.dpadLeft));
    expect(moves, [(PlayerSide.bottom, 0.8), (PlayerSide.top, -1.0)]);
  });

  test('un stick presque au repos arrête la raquette', () {
    events.add(gamepadEvent('a', 0.1, axis: GamepadAxis.leftStickX));
    expect(moves, [(PlayerSide.bottom, 0.0)]);
  });

  test('Start ne compte que quand on appuie', () {
    events
      ..add(gamepadEvent('a', 1, button: GamepadButton.start))
      ..add(gamepadEvent('a', 0, button: GamepadButton.start));
    expect(starts, 1);
  });
}
