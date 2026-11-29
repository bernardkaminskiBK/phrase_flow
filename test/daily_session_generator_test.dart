import 'package:flutter_test/flutter_test.dart';
import 'package:phrase_flow/models/flashcard.dart';
import 'package:phrase_flow/services/daily_session_generator.dart';

void main() {
  const generator = DailySessionGenerator();
  final now = DateTime(2026, 11, 29, 12);

  Flashcard card(
    int id, {
    DateTime? reviewed,
    DateTime? due,
    String? pattern,
  }) => Flashcard(
    id: id,
    hungarian: 'HU $id',
    english: 'EN $id',
    pattern: pattern,
    createdAt: DateTime(2026, 1, 1, 0, id),
    lastReviewedAt: reviewed,
    nextReviewAt: due,
  );

  test('never exceeds the daily practice limit', () {
    final library = List.generate(30, (index) => card(index + 1));
    final result = generator.generate(
      library: library,
      now: now,
      isInitialSession: true,
    );
    expect(result, hasLength(10));
    expect(result.map((item) => item.id).toSet(), hasLength(10));
  });

  test('prioritizes overdue reviews and excludes reviews not yet due', () {
    final reviewed = DateTime(2026, 11, 20);
    final library = [
      card(1, reviewed: reviewed, due: DateTime(2026, 11, 25)),
      card(2, reviewed: reviewed, due: DateTime(2026, 11, 28)),
      card(3, reviewed: reviewed, due: DateTime(2026, 12, 1)),
      card(4),
    ];
    final result = generator.generate(library: library, now: now);
    expect(result.map((item) => item.id), [1, 2, 4]);
  });

  test('introduces at most three new phrases', () {
    final result = generator.generate(
      library: List.generate(12, (index) => card(index + 1)),
      now: now,
    );
    expect(result, hasLength(3));
    expect(result.every((item) => item.isNew), isTrue);
  });

  test('fills all slots with due cards before introducing new ones', () {
    final reviewed = DateTime(2026, 11, 20);
    final library = [
      ...List.generate(
        10,
        (index) => card(
          index + 1,
          reviewed: reviewed,
          due: DateTime(2026, 11, 10 + index),
        ),
      ),
      card(20),
    ];
    final result = generator.generate(library: library, now: now);
    expect(result, hasLength(10));
    expect(result.every((item) => !item.isNew), isTrue);
  });

  test('prefers the strongest new phrase pattern group', () {
    final library = [
      card(1, pattern: 'Unrelated'),
      card(2, pattern: "I'd rather..."),
      card(3, pattern: "I'd rather..."),
      card(4, pattern: "I'd rather..."),
    ];
    final result = generator.generate(library: library, now: now);
    expect(result.map((item) => item.id), [2, 3, 4]);
  });
}
