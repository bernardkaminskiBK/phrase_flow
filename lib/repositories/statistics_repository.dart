import '../database/app_database.dart';
import '../models/flashcard.dart';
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
    final summary =
        (await database.rawQuery('''
      SELECT COALESCE(SUM(correct_count + incorrect_count), 0) AS answers
      FROM flashcards
    ''')).first;
    final groupRows = await database.rawQuery('''
      SELECT phrase_group, COUNT(*) AS phrase_count
      FROM flashcards
      GROUP BY phrase_group
    ''');
    final stats = await database.query(
      'practice_stats',
      columns: ['completed_sessions'],
      where: 'id = 1',
    );
    final counts = {for (final group in PhraseGroup.values) group: 0};
    for (final row in groupRows) {
      counts[PhraseGroup.fromDatabase(row['phrase_group'])] =
          row['phrase_count'] as int;
    }
    return StatisticsSnapshot(
      completedSessions: stats.first['completed_sessions'] as int,
      answerAttempts: summary['answers'] as int,
      groupCounts: counts,
    );
  }
}
