import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/daily_session.dart';

abstract interface class DailySessionRepository {
  Future<DailySession?> getForDate(String date);
  Future<bool> hasAnySession();
  Future<void> save(DailySession session);
}

class SqfliteDailySessionRepository implements DailySessionRepository {
  SqfliteDailySessionRepository(this._appDatabase);
  final AppDatabase _appDatabase;

  @override
  Future<DailySession?> getForDate(String date) async {
    final database = await _appDatabase.database;
    final rows = await database.query(
      'daily_sessions',
      where: 'session_date = ?',
      whereArgs: [date],
      limit: 1,
    );
    return rows.isEmpty ? null : DailySession.fromMap(rows.first);
  }

  @override
  Future<bool> hasAnySession() async {
    final database = await _appDatabase.database;
    final result = Sqflite.firstIntValue(
      await database.rawQuery('SELECT COUNT(*) FROM daily_sessions'),
    );
    return (result ?? 0) > 0;
  }

  @override
  Future<void> save(DailySession session) async {
    final database = await _appDatabase.database;
    await database.insert(
      'daily_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
