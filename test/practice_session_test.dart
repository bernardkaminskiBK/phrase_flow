import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/models/flashcard.dart';
import 'package:phrase_flow/services/practice_session.dart';

import 'fakes.dart';

void main() {
  test('learning practice uses only the five focus phrases', () async {
    final repository = FakeFlashcardRepository(testCards());
    final practice = PracticeSession(flashcards: repository);
    await practice.initialize();

    practice.start(PracticeKind.learning, PracticeType.speaking);

    expect(practice.totalCards, 5);
    expect(practice.currentCard!.group, PhraseGroup.learning);
  });

  test('review practice selects at most five review phrases', () async {
    final repository = FakeFlashcardRepository(testCards(count: 14));
    final practice = PracticeSession(flashcards: repository);
    await practice.initialize();

    practice.start(PracticeKind.review, PracticeType.speaking);

    expect(practice.totalCards, 5);
    expect(
      practice.sessionCards.every((card) => card.group == PhraseGroup.review),
      isTrue,
    );
  });

  test('Again moves the current phrase to the end of the queue', () async {
    final repository = FakeFlashcardRepository(testCards());
    final practice = PracticeSession(flashcards: repository);
    await practice.initialize();
    practice.start(PracticeKind.learning, PracticeType.speaking);
    final firstId = practice.currentCard!.id;

    practice.reveal();
    await practice.markAgain();

    expect(practice.currentCard!.id, isNot(firstId));
    expect(practice.againCount, 1);
    expect(repository.cards.first.incorrectCount, 1);
  });

  test('Learning never accepts more than five phrases', () async {
    final cards = testCards();
    cards[5] = cards[5].copyWith(group: PhraseGroup.unassigned);
    final repository = FakeFlashcardRepository(cards);
    final practice = PracticeSession(flashcards: repository);
    await practice.initialize();

    final moved = await practice.moveToGroup(6, PhraseGroup.learning);

    expect(moved, isFalse);
    expect(practice.learning, hasLength(5));
  });

  test('session result categories are persisted', () async {
    final repository = FakeFlashcardRepository(testCards());
    final practice = PracticeSession(flashcards: repository);
    await practice.initialize();
    practice.start(PracticeKind.learning, PracticeType.speaking);
    final id = practice.currentCard!.id!;

    await practice.saveResults({id: PhraseGroup.mastered});

    expect(
      repository.cards.firstWhere((card) => card.id == id).group,
      PhraseGroup.mastered,
    );
  });
}
