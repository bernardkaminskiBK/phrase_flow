import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/app.dart';
import 'package:phrase_flow/widgets/practice_card.dart';

import 'fakes.dart';

void main() {
  late FakeFlashcardRepository flashcards;
  late FakeDailySessionRepository sessions;

  setUp(() {
    flashcards = FakeFlashcardRepository(testCards());
    sessions = FakeDailySessionRepository();
  });

  testWidgets('reveals an answer and advances the session', (tester) async {
    await tester.pumpWidget(
      PhraseFlowApp(flashcards: flashcards, sessions: sessions),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choose today’s practice'), findsOneWidget);
    await tester.tap(find.text('Full practice'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.text('Hungarian 1'), findsOneWidget);
    await tester.tap(find.text('Reveal answer'));
    await tester.pumpAndSettle();
    expect(find.text('English 1'), findsOneWidget);
    await tester.ensureVisible(find.text('Got it'));
    await tester.pumpAndSettle();
    final cardTop = tester.getTopLeft(find.byType(PracticeCard)).dy;
    await tester.tap(find.text('Got it'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.getTopLeft(find.byType(PracticeCard).last).dy,
      closeTo(cardTop, 0.1),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Hungarian 2'), findsOneWidget);
  });

  testWidgets('saves and clears a new phrase', (tester) async {
    await tester.pumpWidget(
      PhraseFlowApp(flashcards: flashcards, sessions: sessions),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add phrase'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Inkább itthon maradnék.'),
      'Új magyar mondat',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, "I'd rather stay home."),
      'A new English sentence',
    );
    await tester.ensureVisible(find.text('Save phrase'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save phrase'));
    await tester.pumpAndSettle();

    expect(find.text('Phrase saved to your library.'), findsOneWidget);
    expect(flashcards.cards, hasLength(11));
    expect(find.text('Új magyar mondat'), findsNothing);
  });
}
