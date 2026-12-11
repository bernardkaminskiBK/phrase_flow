import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/flashcard.dart';

enum AddFlashcardResult { saved, duplicate }

abstract interface class FlashcardRepository {
  Future<List<Flashcard>> getAll();
  Future<List<Flashcard>> getByIds(List<int> ids);
  Future<AddFlashcardResult> add(Flashcard flashcard);
  Future<AddFlashcardResult> update(Flashcard flashcard);
  Future<void> delete(int id);
  Future<void> updateGroup(int id, PhraseGroup group);
  Future<void> recordCompletedSession();
  Future<void> recordIncorrect(int id);
  Future<void> recordCorrect(
    int id,
    DateTime reviewedAt,
    DateTime nextReviewAt,
  );
}

class SqfliteFlashcardRepository implements FlashcardRepository {
  SqfliteFlashcardRepository(this._appDatabase);
  final AppDatabase _appDatabase;

  @override
  Future<List<Flashcard>> getAll() async {
    final database = await _appDatabase.database;
    final rows = await database.query(
      'flashcards',
      orderBy: 'created_at ASC, id ASC',
    );
    return rows.map(Flashcard.fromMap).toList();
  }

  @override
  Future<List<Flashcard>> getByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final database = await _appDatabase.database;
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await database.query(
      'flashcards',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
    final byId = {
      for (final row in rows) row['id'] as int: Flashcard.fromMap(row),
    };
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  @override
  Future<AddFlashcardResult> add(Flashcard flashcard) async {
    final database = await _appDatabase.database;
    try {
      await database.insert('flashcards', flashcard.toMap()..remove('id'));
      return AddFlashcardResult.saved;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) return AddFlashcardResult.duplicate;
      rethrow;
    }
  }

  @override
  Future<AddFlashcardResult> update(Flashcard flashcard) async {
    final database = await _appDatabase.database;
    try {
      await database.update(
        'flashcards',
        flashcard.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [flashcard.id],
      );
      return AddFlashcardResult.saved;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) return AddFlashcardResult.duplicate;
      rethrow;
    }
  }

  @override
  Future<void> delete(int id) async {
    final database = await _appDatabase.database;
    await database.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateGroup(int id, PhraseGroup group) async {
    final database = await _appDatabase.database;
    await database.update(
      'flashcards',
      {'phrase_group': group.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> recordCompletedSession() async {
    final database = await _appDatabase.database;
    await database.rawUpdate(
      'UPDATE practice_stats SET completed_sessions = completed_sessions + 1 WHERE id = 1',
    );
  }

  @override
  Future<void> recordIncorrect(int id) async {
    final database = await _appDatabase.database;
    await database.rawUpdate(
      'UPDATE flashcards SET incorrect_count = incorrect_count + 1 WHERE id = ?',
      [id],
    );
  }

  @override
  Future<void> recordCorrect(
    int id,
    DateTime reviewedAt,
    DateTime nextReviewAt,
  ) async {
    final database = await _appDatabase.database;
    await database.rawUpdate(
      '''UPDATE flashcards
         SET correct_count = correct_count + 1,
             review_level = review_level + 1,
             last_reviewed_at = ?,
             next_review_at = ?
         WHERE id = ?''',
      [reviewedAt.toIso8601String(), nextReviewAt.toIso8601String(), id],
    );
  }
}
