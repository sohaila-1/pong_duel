import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/main.dart';

void main() {
  testWidgets('le bouton local lance la partie', (tester) async {
    await tester.pumpWidget(const PongApp());
    expect(find.text('Jouer en ligne'), findsOneWidget);

    await tester.tap(find.text('Jouer à 2 ici'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byTooltip('Pause'), findsOneWidget);
  });
}
