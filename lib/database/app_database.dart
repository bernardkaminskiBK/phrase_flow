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
      version: 4,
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
            phrase_group TEXT NOT NULL DEFAULT 'unassigned',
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
        await database.execute('''
          CREATE TABLE practice_stats (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            completed_sessions INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await database.insert('practice_stats', {'id': 1});
        await _seed(database);
        await _importPhrasePack(database);
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await database.execute(
            "ALTER TABLE flashcards ADD COLUMN phrase_group TEXT NOT NULL DEFAULT 'unassigned'",
          );
        }
        if (oldVersion < 3) {
          await database.execute('''
            CREATE TABLE practice_stats (
              id INTEGER PRIMARY KEY CHECK (id = 1),
              completed_sessions INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await database.insert('practice_stats', {'id': 1});
        }
        if (oldVersion < 4) {
          await _importPhrasePack(database);
        }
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
    for (var index = 0; index < cards.length; index++) {
      final card = cards[index];
      batch.insert('flashcards', {
        'hungarian': card.$1,
        'english': card.$2,
        'pattern': card.$3,
        'created_at': createdAt,
        'phrase_group': index < 5 ? 'learning' : 'unassigned',
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> _importPhrasePack(Database database) async {
    final createdAt = DateTime(2026, 12, 11).toIso8601String();
    const cards = [
      ('Úgy értem, hogy…', 'What I mean is…', 'learning'),
      ('Az a helyzet, hogy…', 'The thing is…', 'learning'),
      ('Kezdek hozzászokni.', 'I’m getting used to it.', 'learning'),
      (
        'Még nem volt alkalmam tesztelni.',
        'I haven’t had a chance to test it yet.',
        'learning',
      ),
      ('Eszembe jutott valami.', 'Something occurred to me.', 'learning'),
      (
        'Nem akartalak félbeszakítani.',
        'I didn’t mean to interrupt you.',
        'review',
      ),
      ('Éppen indulni készültem.', 'I was about to leave.', 'review'),
      ('Még nem vagyok biztos benne.', 'I’m not sure yet.', 'review'),
      ('Attól függ.', 'It depends.', 'review'),
      ('Majd kitalálom.', 'I’ll figure it out.', 'review'),
      ('Ennek van értelme.', 'That makes sense.', 'review'),
      ('Majd meglátjuk.', 'We’ll see.', 'review'),
      ('Egyetértek veled.', 'I agree with you.', 'mastered'),
      ('Semmi probléma.', 'No problem.', 'mastered'),
      ('Majd szólok.', 'I’ll let you know.', 'unassigned'),
      ('Nem erre gondoltam.', 'That’s not what I meant.', 'unassigned'),
      ('Adj egy kis időt.', 'Give me a moment.', 'unassigned'),
      ('Ezt még át kell gondolnom.', 'I need to think about it.', 'unassigned'),
      ('Nem sietek.', 'I’m not in a hurry.', 'unassigned'),
      ('Ez rajtad múlik.', 'It’s up to you.', 'unassigned'),
    ];
    final batch = database.batch();
    batch.update(
      'flashcards',
      {'phrase_group': 'unassigned'},
      where: 'phrase_group = ?',
      whereArgs: ['learning'],
    );
    for (final card in cards) {
      batch.insert('flashcards', {
        'hungarian': card.$1,
        'english': card.$2,
        'created_at': createdAt,
        'phrase_group': card.$3,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      batch.update(
        'flashcards',
        {'phrase_group': card.$3},
        where: 'hungarian = ? AND english = ?',
        whereArgs: [card.$1, card.$2],
      );
    }
    await batch.commit(noResult: true);
  }
}
