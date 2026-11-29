import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final databasePath = join(await getDatabasesPath(), 'phrase_flow.db');
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE flashcards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hungarian TEXT NOT NULL,
            english TEXT NOT NULL,
            pattern TEXT,
            created_at TEXT NOT NULL,
            last_reviewed_at TEXT,
            next_review_at TEXT,
            review_level INTEGER NOT NULL DEFAULT 0,
            correct_count INTEGER NOT NULL DEFAULT 0,
            incorrect_count INTEGER NOT NULL DEFAULT 0,
            UNIQUE(hungarian, english)
          )
        ''');
        await database.execute('''
          CREATE TABLE daily_sessions (
            session_date TEXT PRIMARY KEY,
            selected_ids TEXT NOT NULL,
            queue_ids TEXT NOT NULL,
            completed_ids TEXT NOT NULL,
            correct_attempts INTEGER NOT NULL DEFAULT 0,
            incorrect_attempts INTEGER NOT NULL DEFAULT 0,
            is_complete INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await _seed(database);
      },
    );
  }

  Future<void> _seed(Database database) async {
    final createdAt = DateTime(2025, 1, 1).toIso8601String();
    const cards = [
      (
        'Nem tudom, hogyan magyarázzam el.',
        "I don't know how to explain it.",
        "I don't know how to...",
      ),
      (
        'Nem tudom, hogyan mondjam ezt angolul.',
        "I don't know how to say this in English.",
        "I don't know how to...",
      ),
      (
        'Nem tudom, hogyan kezdjem el.',
        "I don't know how to start.",
        "I don't know how to...",
      ),
      (
        'Nem tudom, hogyan oldjam meg ezt.',
        "I don't know how to solve this.",
        "I don't know how to...",
      ),
      (
        'Nem tudom, hogyan működik.',
        "I don't know how it works.",
        "I don't know how...",
      ),
      (
        'Nem vagyok biztos benne, hogy értem.',
        "I'm not sure if I understand.",
        "I'm not sure if...",
      ),
      (
        'Nem vagyok biztos benne, hogy működni fog.',
        "I'm not sure if it will work.",
        "I'm not sure if...",
      ),
      ('Inkább itthon maradnék.', "I'd rather stay home.", "I'd rather..."),
      (
        'Inkább később csinálnám meg.',
        "I'd rather do it later.",
        "I'd rather...",
      ),
      (
        'Amennyire tudom, működik.',
        'As far as I know, it works.',
        'As far as I know...',
      ),
    ];
    final batch = database.batch();
    for (final card in cards) {
      batch.insert('flashcards', {
        'hungarian': card.$1,
        'english': card.$2,
        'pattern': card.$3,
        'created_at': createdAt,
      });
    }
    await batch.commit(noResult: true);
  }
}
