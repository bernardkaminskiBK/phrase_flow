import 'package:phrase_flow/models/daily_session.dart';
import 'package:phrase_flow/models/flashcard.dart';
import 'package:phrase_flow/repositories/daily_session_repository.dart';
import 'package:phrase_flow/repositories/flashcard_repository.dart';

class FakeFlashcardRepository implements FlashcardRepository {
  FakeFlashcardRepository([List<Flashcard>? initial]) : cards = [...?initial];

  final List<Flashcard> cards;
  int _nextId = 1000;

  @override
  Future<AddFlashcardResult> add(Flashcard flashcard) async {
    final duplicate = cards.any(
      (card) =>
          card.hungarian == flashcard.hungarian &&
          card.english == flashcard.english,
    );
    if (duplicate) return AddFlashcardResult.duplicate;
    cards.add(flashcard.copyWith(id: _nextId++));
    return AddFlashcardResult.saved;
  }

  @override
  Future<List<Flashcard>> getAll() async => [...cards];

  @override
  Future<List<Flashcard>> getByIds(List<int> ids) async => [
    for (final id in ids) cards.firstWhere((card) => card.id == id),
  ];

  @override
  Future<void> recordCorrect(
    int id,
    DateTime reviewedAt,
    DateTime nextReviewAt,
  ) async {
    final index = cards.indexWhere((card) => card.id == id);
    cards[index] = cards[index].copyWith(
      lastReviewedAt: reviewedAt,
      nextReviewAt: nextReviewAt,
      reviewLevel: cards[index].reviewLevel + 1,
      correctCount: cards[index].correctCount + 1,
    );
  }

  @override
  Future<void> recordIncorrect(int id) async {
    final index = cards.indexWhere((card) => card.id == id);
    cards[index] = cards[index].copyWith(
      incorrectCount: cards[index].incorrectCount + 1,
    );
  }
}

class FakeDailySessionRepository implements DailySessionRepository {
  final Map<String, DailySession> sessions = {};

  @override
  Future<DailySession?> getForDate(String date) async => sessions[date];

  @override
  Future<bool> hasAnySession() async => sessions.isNotEmpty;

  @override
  Future<void> save(DailySession session) async {
    sessions[session.date] = session;
  }
}

List<Flashcard> testCards({int count = 10}) => List.generate(
  count,
  (index) => Flashcard(
    id: index + 1,
    hungarian: 'Hungarian ${index + 1}',
    english: 'English ${index + 1}',
    pattern: index < 3 ? 'Shared pattern' : 'Pattern $index',
    createdAt: DateTime(2025, 1, 1, 0, index),
  ),
);
