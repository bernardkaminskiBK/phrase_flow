import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/app.dart';

import 'fakes.dart';

void main() {
  late FakeFlashcardRepository flashcards;

  setUp(() {
    flashcards = FakeFlashcardRepository(testCards());
  });

  testWidgets('reveals an answer and advances the session', (tester) async {
    await tester.pumpWidget(PhraseFlowApp(flashcards: flashcards));
    await tester.pumpAndSettle();
    expect(find.text("Let's practice"), findsOneWidget);
    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speaking'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Hungarian 1'), findsOneWidget);
    await tester.tap(find.text('Reveal answer'));
    await tester.pumpAndSettle();
    expect(find.text('English 1'), findsOneWidget);
    await tester.ensureVisible(find.text('Got it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Hungarian 2'), findsOneWidget);
  });

  testWidgets('saves and clears a new phrase', (tester) async {
    await tester.pumpWidget(PhraseFlowApp(flashcards: flashcards));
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
