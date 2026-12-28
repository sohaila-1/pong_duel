import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/game/game_phase.dart';
import 'package:pong_duel/input/keyboard_input.dart';

KeyEvent down(PhysicalKeyboardKey key, [LogicalKeyboardKey? logicalKey]) =>
    KeyDownEvent(
      physicalKey: key,
      logicalKey: logicalKey ?? LogicalKeyboardKey.keyA,
      timeStamp: Duration.zero,
    );

KeyEvent up(PhysicalKeyboardKey key) => KeyUpEvent(
  physicalKey: key,
  logicalKey: LogicalKeyboardKey.keyA,
  timeStamp: Duration.zero,
);

void main() {
  late List<(PlayerSide, double)> moves;
  late int pauses;
  late KeyboardInput keyboard;

  setUp(() {
    moves = [];
    pauses = 0;
    keyboard = KeyboardInput(
      onMove: (player, direction) => moves.add((player, direction)),
      onPause: () => pauses++,
    );
  });

  test('chaque joueur a ses touches', () {
    keyboard
      ..handle(down(PhysicalKeyboardKey.keyA))
      ..handle(down(PhysicalKeyboardKey.arrowRight));
    expect(moves, [(PlayerSide.top, -1.0), (PlayerSide.bottom, 1.0)]);
  });

  test('en ligne, toutes les touches dirigent sa propre raquette', () {
    keyboard.handle(
      down(PhysicalKeyboardKey.keyD),
      localSide: PlayerSide.bottom,
    );
    expect(moves, [(PlayerSide.bottom, 1.0)]);
  });

  test('relâcher une touche ne coupe pas la touche opposée', () {
    keyboard
      ..handle(down(PhysicalKeyboardKey.arrowLeft))
      ..handle(down(PhysicalKeyboardKey.arrowRight))
      ..handle(up(PhysicalKeyboardKey.arrowLeft));
    expect(moves.last, (PlayerSide.bottom, 1.0));

    keyboard.handle(up(PhysicalKeyboardKey.arrowRight));
    expect(moves.last, (PlayerSide.bottom, 0.0));
  });

  test('Échap met en pause, les autres touches sont ignorées', () {
    expect(
      keyboard.handle(
        down(PhysicalKeyboardKey.escape, LogicalKeyboardKey.escape),
      ),
      isTrue,
    );
    expect(pauses, 1);
    expect(keyboard.handle(down(PhysicalKeyboardKey.keyZ)), isFalse);
    expect(moves, isEmpty);
  });
}
