import '../database/app_database.dart';
import '../models/daily_session.dart';
import '../models/statistics_snapshot.dart';

abstract interface class StatisticsRepository {
  Future<StatisticsSnapshot> load(DateTime now);
}

class SqfliteStatisticsRepository implements StatisticsRepository {
  SqfliteStatisticsRepository(this._appDatabase);
  final AppDatabase _appDatabase;

  @override
  Future<StatisticsSnapshot> load(DateTime now) async {
    final database = await _appDatabase.database;
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final firstDay = today.subtract(const Duration(days: 6));

    final libraryRows = await database.rawQuery(
      '''
      SELECT COUNT(*) AS total,
             SUM(CASE WHEN last_reviewed_at IS NULL THEN 1 ELSE 0 END) AS new_count,
             SUM(CASE WHEN last_reviewed_at IS NOT NULL
                       AND next_review_at < ? THEN 1 ELSE 0 END) AS due_count
      FROM flashcards
    ''',
      [tomorrow.toIso8601String()],
    );
    final library = libraryRows.first;

    final sessionRows = await database.query(
      'daily_sessions',
      where: 'session_date BETWEEN ? AND ?',
      whereArgs: [_key(firstDay), _key(today)],
      orderBy: 'session_date ASC',
    );
    final sessions = {
      for (final row in sessionRows)
        row['session_date'] as String: DailySession.fromMap(row),
    };
    final todaySession = sessions[_key(today)];
    final activity = List.generate(7, (index) {
      final date = firstDay.add(Duration(days: index));
      return DailyActivity(
        date: date,
        completed: sessions[_key(date)]?.completedIds.length ?? 0,
      );
    });

    final attentionRows = await database.query(
      'flashcards',
      columns: ['hungarian', 'english', 'incorrect_count'],
      where: 'incorrect_count > 0',
      orderBy: 'incorrect_count DESC, last_reviewed_at DESC',
      limit: 3,
    );

    return StatisticsSnapshot(
      todayCompleted: todaySession?.completedIds.length ?? 0,
      todayTotal: todaySession?.selectedIds.length ?? 0,
      todayCorrect: todaySession?.correctAttempts ?? 0,
      todayIncorrect: todaySession?.incorrectAttempts ?? 0,
      libraryTotal: library['total'] as int? ?? 0,
      newPhrases: library['new_count'] as int? ?? 0,
      duePhrases: library['due_count'] as int? ?? 0,
      activity: activity,
      needsAttention:
          attentionRows
              .map(
                (row) => AttentionPhrase(
                  hungarian: row['hungarian'] as String,
                  english: row['english'] as String,
                  incorrectCount: row['incorrect_count'] as int,
                ),
              )
              .toList(),
    );
  }

  String _key(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
