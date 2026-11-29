import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/services/practice_session.dart';

import 'fakes.dart';

void main() {
  test('quick session choice is persisted and restored for the day', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final now = DateTime(2026, 11, 29, 12);
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => now,
    );
    await practice.initialize();
    expect(practice.needsSessionChoice, isTrue);

    await practice.createTodaySession(5);
    expect(practice.totalCards, 5);
    expect(practice.needsSessionChoice, isFalse);

    final restored = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => now,
    );
    await restored.initialize();
    expect(restored.needsSessionChoice, isFalse);
    expect(restored.totalCards, 5);
  });

  test('Again persists the queue order and incorrect attempt', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => DateTime(2026, 11, 29, 12),
    );
    await practice.initialize();
    await practice.createTodaySession(10);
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
    await practice.createTodaySession(10);

    practice.reveal();
    await practice.markGotIt();

    expect(practice.completedCards, 1);
    expect(flashcards.cards.first.correctCount, 1);
    expect(flashcards.cards.first.reviewLevel, 1);
    expect(flashcards.cards.first.nextReviewAt, DateTime(2026, 11, 30));
  });

  test('deleting a selected phrase updates queue and denominator', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => DateTime(2026, 11, 29, 12),
    );
    await practice.initialize();
    await practice.createTodaySession(10);
    final deletedId = practice.currentCard!.id!;

    await flashcards.delete(deletedId);
    await practice.removeDeletedCard(deletedId);

    expect(practice.totalCards, 9);
    expect(practice.completedCards, 0);
    expect(practice.currentCard!.id, isNot(deletedId));
    expect(
      sessions.sessions.values.single.selectedIds,
      isNot(contains(deletedId)),
    );
    expect(
      sessions.sessions.values.single.queueIds,
      isNot(contains(deletedId)),
    );
  });

  test('bonus replay does not change persisted review progress', () async {
    final flashcards = FakeFlashcardRepository(testCards());
    final sessions = FakeDailySessionRepository();
    final practice = PracticeSession(
      flashcards: flashcards,
      sessions: sessions,
      now: () => DateTime(2026, 11, 29, 12),
    );
    await practice.initialize();
    await practice.createTodaySession(10);
    for (var index = 0; index < 10; index++) {
      practice.reveal();
      await practice.markGotIt();
    }
    final persisted = sessions.sessions.values.single;
    final correctBeforeReplay = flashcards.cards.first.correctCount;

    await practice.startBonusReplay();
    practice.reveal();
    await practice.markGotIt();

    expect(practice.completedCards, 1);
    expect(flashcards.cards.first.correctCount, correctBeforeReplay);
    expect(sessions.sessions.values.single, same(persisted));
    expect(sessions.sessions.values.single.isComplete, isTrue);
  });
}
