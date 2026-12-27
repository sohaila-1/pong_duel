import 'package:flutter_test/flutter_test.dart';
import 'package:pong_duel/main.dart';

void main() {
  testWidgets('le bouton Jouer lance la partie', (tester) async {
    await tester.pumpWidget(const PongApp());
    expect(find.text('Jouer'), findsOneWidget);

    await tester.tap(find.text('Jouer'));
    await tester.pump();

    expect(find.text('Jouer'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });
}
