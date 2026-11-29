import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/services/practice_session.dart';

import 'fakes.dart';

void main() {
  test('Again persists the queue order and incorrect attempt', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => DateTime(2026, 11, 29, 12),
    );
    await practice.initialize();
    final firstId = practice.currentCard!.id;

    practice.reveal();
    await practice.markAgain();

    expect(practice.currentCard!.id, isNot(firstId));
    expect(practice.totalAttempts, 1);
    expect(practice.completedCards, 0);
    expect(flashcards.cards.first.incorrectCount, 1);
    expect(sessions.sessions.values.single.queueIds.last, firstId);
  });

  test('Got it persists review progress for the following day', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final now = DateTime(2026, 11, 29, 12);
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => now,
    );
    await practice.initialize();

    practice.reveal();
    await practice.markGotIt();

    expect(practice.completedCards, 1);
    expect(flashcards.cards.first.correctCount, 1);
    expect(flashcards.cards.first.reviewLevel, 1);
    expect(flashcards.cards.first.nextReviewAt, DateTime(2026, 11, 30));
  });
}
