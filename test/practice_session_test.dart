import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/repositories/flashcard_repository.dart';
import 'package:phrase_flow/services/practice_session.dart';

void main() {
  test('Again moves the current card to the end and counts the attempt', () {
    final session = PracticeSession(const MockFlashcardRepository());
    final firstCard = session.currentCard;

    session.reveal();
    session.markAgain();

    expect(session.currentCard, isNot(firstCard));
    expect(session.totalAttempts, 1);
    expect(session.completedCards, 0);
    expect(session.isRevealed, isFalse);
  });

  test('session completes and can restart', () {
    final session = PracticeSession(const MockFlashcardRepository());

    for (var index = 0; index < session.totalCards; index++) {
      session.reveal();
      session.markGotIt();
    }

    expect(session.isComplete, isTrue);
    expect(session.completedCards, 10);
    expect(session.totalAttempts, 10);

    session.restart();
    expect(session.isComplete, isFalse);
    expect(session.completedCards, 0);
    expect(session.totalAttempts, 0);
  });
}
