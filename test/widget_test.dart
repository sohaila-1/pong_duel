import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/main.dart';
import 'package:pong_duel/state/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  required String language,
}) async {
  SharedPreferences.setMockInitialValues({'language_code': language});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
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
}
