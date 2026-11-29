import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/app.dart';
import 'package:phrase_flow/widgets/practice_card.dart';

void main() {
  testWidgets('reveals an answer and advances the session', (tester) async {
    await tester.pumpWidget(const PhraseFlowApp());
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.text('Nem tudom, hogyan magyarázzam el.'), findsOneWidget);
    expect(find.text("I don't know how to explain it."), findsNothing);
    await tester.tap(find.text('Reveal answer'));
    await tester.pumpAndSettle();
    expect(find.text("I don't know how to explain it."), findsOneWidget);
    await tester.ensureVisible(find.text('Got it'));
    await tester.pumpAndSettle();
    final cardTopBeforeAdvance =
        tester.getTopLeft(find.byType(PracticeCard)).dy;
    await tester.tap(find.text('Got it'));
    await tester.pump(const Duration(milliseconds: 100));
    final incomingCardTop =
        tester.getTopLeft(find.byType(PracticeCard).last).dy;
    expect(incomingCardTop, closeTo(cardTopBeforeAdvance, 0.1));
    await tester.pumpAndSettle();
    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Nem tudom, hogyan mondjam ezt angolul.'), findsOneWidget);
  });

  testWidgets('bottom navigation opens placeholder screens', (tester) async {
    await tester.pumpWidget(const PhraseFlowApp());
    await tester.tap(find.text('Add phrase'));
    await tester.pumpAndSettle();
    expect(
      find.text('Phrase creation is coming in a future phase.'),
      findsOneWidget,
    );
  });
}
