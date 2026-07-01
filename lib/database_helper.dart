import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/journal_entry.dart';
import '../models/user_stats.dart';

class DatabaseHelper {
  // ✅ Singleton
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static Database? _database;

  static const _dbName = 'project_zoro.db';
  static const _dbVersion = 1;

  static const tableHabits = 'habits';
  static const tableHabitLogs = 'habit_logs';
  static const tableJournal = 'journal_entries';
  static const tableUserStats = 'user_stats';

  // ───────── DB INIT ─────────

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE $tableHabits (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      color_hex TEXT NOT NULL,
      category TEXT NOT NULL,
      target_count INTEGER NOT NULL,
      created_at TEXT NOT NULL,
      is_active INTEGER NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE $tableHabitLogs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      habit_id INTEGER NOT NULL,
      log_date TEXT NOT NULL,
      is_done INTEGER NOT NULL,
      xp_earned INTEGER NOT NULL,
      UNIQUE(habit_id, log_date)
    )
    ''');

    await db.execute('''
    CREATE TABLE $tableJournal (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entry_date TEXT UNIQUE,
      content TEXT,
      mood INTEGER,
      xp_earned INTEGER,
      created_at TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE $tableUserStats (
      id INTEGER PRIMARY KEY,
      total_xp INTEGER,
      current_level INTEGER,
      current_streak INTEGER,
      longest_streak INTEGER,
      last_active_date TEXT,
      total_habits_done INTEGER,
      total_journal_entries INTEGER
    )
    ''');

    await db.insert(tableUserStats, {
      'id': 1,
      'total_xp': 0,
      'current_level': 1,
      'current_streak': 0,
      'longest_streak': 0,
      'total_habits_done': 0,
      'total_journal_entries': 0,
    });
  }

  // ───────── HABITS ─────────

  Future<List<Habit>> getActiveHabits() async {
    final db = await database;
    final maps = await db.query(tableHabits, where: 'is_active = 1');
    return maps.map((e) => Habit.fromMap(e)).toList();
  }

  Future<void> insertHabit(Habit habit) async {
    final db = await database;
    await db.insert(tableHabits, habit.toMap());
  }

  Future<void> completeHabit(int habitId) async {
    final db = await database;
    final today = _formatDate(DateTime.now());

    await db.insert(
      tableHabitLogs,
      {
        'habit_id': habitId,
        'log_date': today,
        'is_done': 1,
        'xp_earned': 50,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await addXp(50);
    await incrementHabitsDone();
    await updateStreak();
  }

  // ───────── JOURNAL ─────────

  Future<void> insertOrUpdateJournal(JournalEntry entry) async {
    final db = await database;

    await db.insert(
      tableJournal,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await addXp(20);
    await incrementJournalEntries();
    await updateStreak();
  }

  Future<List<JournalEntry>> getJournalEntries() async {
    final db = await database;
    final maps = await db.query(tableJournal, orderBy: 'entry_date DESC');
    return maps.map((e) => JournalEntry.fromMap(e)).toList();
  }

  Future<JournalEntry?> getTodayEntry() async {
    final db = await database;
    final today = _formatDate(DateTime.now());

    final maps = await db.query(
      tableJournal,
      where: 'entry_date = ?',
      whereArgs: [today],
    );

    if (maps.isEmpty) return null;
    return JournalEntry.fromMap(maps.first);
  }

  Future<void> deleteJournalEntry(int id) async {
    final db = await database;
    await db.delete(tableJournal, where: 'id = ?', whereArgs: [id]);
  }

  // ───────── STATS ─────────

  Future<UserStats> getStats() async {
    final db = await database;
    final maps = await db.query(tableUserStats, where: 'id = 1');

    // ✅ FIX: prevent crash if empty
    if (maps.isEmpty) {
      return const UserStats(
        totalXp: 0,
        currentLevel: 1,
        currentStreak: 0,
        longestStreak: 0,
        totalHabitsDone: 0,
        totalJournalEntries: 0,
      );
    }

    return UserStats.fromMap(maps.first);
  }

  Future<void> updateStats(UserStats stats) async {
    final db = await database;
    await db.update(
      tableUserStats,
      stats.toMap(),
      where: 'id = 1',
    );
  }

  Future<UserStats> addXpAndUpdate(int xp, {required bool isHabit}) async {
    await addXp(xp);

    if (isHabit) {
      await incrementHabitsDone();
    } else {
      await incrementJournalEntries();
    }

    await updateStreak();

    return await getStats();
  }

  Future<void> addXp(int xp) async {
    final db = await database;

    await db.rawUpdate(
      'UPDATE $tableUserStats SET total_xp = total_xp + ? WHERE id = 1',
      [xp],
    );

    final stats = await getStats();
    final newLevel = (stats.totalXp ~/ 2000) + 1;

    await db.update(
      tableUserStats,
      {'current_level': newLevel},
      where: 'id = 1',
    );
  }

  Future<void> updateStreak() async {
    final db = await database;
    final stats = await getStats();

    final today = _formatDate(DateTime.now());
    final yesterday =
        _formatDate(DateTime.now().subtract(const Duration(days: 1)));

    int newStreak = 1;

    if (stats.lastActiveDate == yesterday) {
      newStreak = stats.currentStreak + 1;
    }

    final longest =
        newStreak > stats.longestStreak ? newStreak : stats.longestStreak;

    await db.update(
      tableUserStats,
      {
        'current_streak': newStreak,
        'longest_streak': longest,
        'last_active_date': today,
      },
      where: 'id = 1',
    );
  }

  Future<void> incrementHabitsDone() async {
    final db = await database;
    await db.rawUpdate(
        'UPDATE $tableUserStats SET total_habits_done = total_habits_done + 1 WHERE id = 1');
  }

  Future<void> incrementJournalEntries() async {
    final db = await database;
    await db.rawUpdate(
        'UPDATE $tableUserStats SET total_journal_entries = total_journal_entries + 1 WHERE id = 1');
  }

  // ───────── ANALYTICS ─────────

  Future<Map<int, List<bool>>> getHabitWeeklyMatrix() async {
    final db = await database;
    final habits = await getActiveHabits();
    final result = <int, List<bool>>{};

    for (var habit in habits) {
      if (habit.id == null) continue;
      final boolList = <bool>[];
      for (int i = 6; i >= 0; i--) {
        final date = _formatDate(DateTime.now().subtract(Duration(days: i)));
        final logs = await db.query(
          tableHabitLogs,
          where: 'habit_id = ? AND log_date = ? AND is_done = 1',
          whereArgs: [habit.id, date],
        );
        boolList.add(logs.isNotEmpty);
      }
      result[habit.id!] = boolList;
    }
    return result;
  }

  Future<Map<String, double>> getDailyCompletionMap(int days) async {
    final db = await database;
    final habits = await db.query(tableHabits, where: 'is_active = 1');

    final total = habits.length;
    final result = <String, double>{};

    for (int i = days - 1; i >= 0; i--) {
      final date = _formatDate(DateTime.now().subtract(Duration(days: i)));

      if (total == 0) {
        result[date] = 0;
        continue;
      }

      final logs = await db.query(
        tableHabitLogs,
        where: 'log_date = ? AND is_done = 1',
        whereArgs: [date],
      );

      result[date] = (logs.length / total) * 100;
    }

    return result;
  }

  Future<Map<String, double>> getCategoryCompletion() async {
    final db = await database;

    final result = <String, double>{};

    final data = await db.rawQuery('''
      SELECT h.category as category,
      COUNT(*) as total,
      SUM(CASE WHEN hl.is_done = 1 THEN 1 ELSE 0 END) as done
      FROM $tableHabits h
      LEFT JOIN $tableHabitLogs hl ON h.id = hl.habit_id
      WHERE h.is_active = 1
      GROUP BY h.category
    ''');

    for (var row in data) {
      final total = row['total'] as int;
      final done = (row['done'] ?? 0) as int;

      result[row['category'] as String] = total == 0 ? 0 : (done / total) * 100;
    }

    return result;
  }

  // ───────── HELPERS ─────────

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
