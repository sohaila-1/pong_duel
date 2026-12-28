import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/audio/sound_player.dart';
import 'package:pong_duel/main.dart';
import 'package:pong_duel/state/game_providers.dart';
import 'package:pong_duel/state/locale_provider.dart';
import 'package:pong_duel/state/sound_provider.dart';
import 'package:pong_duel/ui/game_screen.dart';
import 'package:pong_duel/ui/score_view.dart';
import 'package:pong_duel/ui/sprite_atlas.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remplace le vrai lecteur, indisponible pendant les tests.
class SilentSoundPlayer extends SoundPlayer {
  @override
  void play(GameSound sound) {}
}

/// Remplace le chargement de l'atlas par une image vide.
ui.Image emptyAtlas() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder);
  return recorder.endRecording().toImageSync(448, 160);
}

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  required String language,
}) async {
  SharedPreferences.setMockInitialValues({'language_code': language});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        soundPlayerProvider.overrideWithValue(SilentSoundPlayer()),
        spriteAtlasProvider.overrideWithValue(emptyAtlas()),
      ],
      child: const PongApp(),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

void main() {
  testWidgets('on peut lancer, mettre en pause et quitter une partie', (
    tester,
  ) async {
    await pumpApp(tester, language: 'fr');

    await tester.tap(find.text('Jouer à 2 ici'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Reprendre'), findsOneWidget);

    await tester.tap(find.text('Quitter'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Jouer en ligne'), findsOneWidget);
  });

  testWidgets('la langue change et le choix est enregistré', (tester) async {
    final preferences = await pumpApp(tester, language: 'fr');
    expect(find.text('Jouer en ligne'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Play online'), findsOneWidget);
    expect(preferences.getString('language_code'), 'en');
  });

  testWidgets('une adresse vide est refusée', (tester) async {
    await pumpApp(tester, language: 'en');
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Play online'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid address'), findsOneWidget);
  });

  testWidgets('on peut couper le son, et le choix est enregistré', (
    tester,
  ) async {
    final preferences = await pumpApp(tester, language: 'fr');
    await tester.ensureVisible(find.text('Sons'));
    await tester.tap(find.text('Sons'));
    await tester.pumpAndSettle();
    expect(preferences.getBool('sound_enabled'), isFalse);
  });

  testWidgets('on peut activer l\'inclinaison, et le choix est enregistré', (
    tester,
  ) async {
    final preferences = await pumpApp(tester, language: 'fr');
    await tester.ensureVisible(find.text('Incliner pour jouer'));
    await tester.tap(find.text('Incliner pour jouer'));
    await tester.pumpAndSettle();
    expect(preferences.getBool('tilt_enabled'), isTrue);

    await tester.tap(find.text('Incliner pour jouer'));
    await tester.pumpAndSettle();
    expect(preferences.getBool('tilt_enabled'), isFalse);
  });

  testWidgets('en solo, on peut mettre en pause', (tester) async {
    await pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Jouer contre l\'ordinateur'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Reprendre'), findsOneWidget);
  });

  testWidgets('une tape rapide place la raquette', (tester) async {
    await pumpApp(tester, language: 'fr');
    await tester.tap(find.text('Jouer contre l\'ordinateur'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final screen = tester.state<ConsumerState<GameScreen>>(
      find.byType(GameScreen),
    );
    final engine = screen.ref
        .read(gameControllerProvider(screen.widget.session))
        .engine;
    final field = tester.getRect(find.byType(ScoreView));
    await tester.tapAt(field.topLeft + field.size.bottomRight(Offset.zero) / 4);
    // Un quart de l'écran, avec la marge de la caméra (30) et son décalage.
    expect(engine.bottomPaddleX, closeTo(210, 20));
  });
}
