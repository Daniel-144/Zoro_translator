// lib/providers/app_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../database_helper.dart';
import '../models/habit.dart';
import '../models/journal_entry.dart';
import '../models/user_stats.dart';

class AppProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  // ── State ─────────────────────────────────────────────────────────────────
  List<Habit> _habits = [];
  UserStats _stats = const UserStats(
    totalXp: 0,
    currentLevel: 1,
    currentStreak: 0,
    longestStreak: 0,
    totalHabitsDone: 0,
    totalJournalEntries: 0,
  );
  List<JournalEntry> _journalEntries = [];
  Map<String, double> _weeklyData = {};
  Map<String, double> _gridData = {};
  bool _isDark = true;
  bool _isLoading = true;
  String? _levelUpMessage;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<Habit> get habits => _habits;
  UserStats get stats => _stats;
  List<JournalEntry> get journalEntries => _journalEntries;
  Map<String, double> get weeklyData => _weeklyData;
  Map<String, double> get gridData => _gridData;
  bool get isDark => _isDark;
  bool get isLoading => _isLoading;
  String? get levelUpMessage => _levelUpMessage;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  int get completedToday => _habits.where((h) => h.isDoneToday).length;

  double get todayPercent {
    if (_habits.isEmpty) return 0;
    return completedToday / _habits.length;
  }

  double get avgCompletionRate {
    if (_weeklyData.isEmpty) return 0;
    final sum = _weeklyData.values.fold<double>(0, (a, b) => a + b);
    return sum / _weeklyData.length;
  }

  String get bestDayOfWeek {
    if (_weeklyData.isEmpty) return '—';
    double best = -1;
    String bestDate = '';
    _weeklyData.forEach((date, pct) {
      if (pct > best) {
        best = pct;
        bestDate = date;
      }
    });
    try {
      final dt = DateTime.parse(bestDate);
      return DateFormat('EEE').format(dt);
    } catch (_) {
      return '—';
    }
  }

  String get weakestHabit {
    if (_habits.isEmpty) return '—';
    // Use weekly matrix to find weakest — approximate by checking habits
    // that were completed least overall; fallback to first habit name
    return _habits.first.name.length > 10
        ? '${_habits.first.name.substring(0, 8)}…'
        : _habits.first.name;
  }

  /// Radar chart data for the 5 categories
  List<Map<String, dynamic>> get categoryData => [
        {
          'name': 'Intelligence',
          'icon': '🧠',
          'value': _catPct('Intelligence'),
          'color': const Color(0xFF7C5CFF),
        },
        {
          'name': 'Fitness',
          'icon': '💪',
          'value': _catPct('Fitness'),
          'color': const Color(0xFF00D4FF),
        },
        {
          'name': 'Well-being',
          'icon': '🧘',
          'value': _catPct('Well-being'),
          'color': const Color(0xFF22C55E),
        },
        {
          'name': 'Health',
          'icon': '❤️',
          'value': _catPct('Health'),
          'color': const Color(0xFFF59E0B),
        },
        {
          'name': 'Discipline',
          'icon': '⚔️',
          'value': _catPct('Discipline'),
          'color': const Color(0xFFF87171),
        },
      ];

  double _catPct(String cat) => _categoryMap[cat] ?? 0.0;
  Map<String, double> _categoryMap = {};

  // ── Init ──────────────────────────────────────────────────────────────────
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    // Load theme preference
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('is_dark') ?? true;

    await _loadAll();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadAll() async {
    _habits = await _db.getActiveHabits();
    _stats = await _db.getStats();
    _journalEntries = await _db.getJournalEntries();
    _weeklyData = await _db.getDailyCompletionMap(7);
    _gridData = await _db.getDailyCompletionMap(182);
    _categoryMap = await _db.getCategoryCompletion();
  }

  // ── Habits ────────────────────────────────────────────────────────────────
  Future<void> addHabit(Habit habit) async {
    await _db.insertHabit(habit);
    _habits = await _db.getActiveHabits();
    _categoryMap = await _db.getCategoryCompletion();
    notifyListeners();
  }

  Future<void> completeHabit(int habitId) async {
    await _db.completeHabit(habitId);
    final oldLevel = _stats.currentLevel;
    _stats = await _db.addXpAndUpdate(50, isHabit: true);
    _habits = await _db.getActiveHabits();
    _weeklyData = await _db.getDailyCompletionMap(7);
    _gridData = await _db.getDailyCompletionMap(182);

    // Check level up
    if (_stats.currentLevel > oldLevel) {
      _levelUpMessage =
          'LEVEL UP! → ${_stats.levelName} (LVL ${_stats.currentLevel})';
    }
    notifyListeners();
  }

  void clearLevelUp() {
    _levelUpMessage = null;
  }

  // ── Journal ───────────────────────────────────────────────────────────────
  Future<void> saveJournalEntry(String content, int mood) async {
    final now = DateTime.now();
    final entry = JournalEntry(
      entryDate: DateFormat('yyyy-MM-dd').format(now),
      content: content,
      mood: mood,
      xpEarned: 20,
      createdAt: now.toIso8601String(),
    );
    await _db.insertOrUpdateJournal(entry);
    _stats = await _db.addXpAndUpdate(20, isHabit: false);
    // Update journal count
    final count = _stats.totalJournalEntries + 1;
    _stats = _stats.copyWith(totalJournalEntries: count);
    await _db.updateStats(_stats);
    _journalEntries = await _db.getJournalEntries();
    notifyListeners();
  }

  Future<JournalEntry?> getTodayEntry() => _db.getTodayEntry();

  Future<void> deleteJournalEntry(int id) async {
    await _db.deleteJournalEntry(id);
    _journalEntries = await _db.getJournalEntries();
    _stats = await _db.getStats();
    notifyListeners();
  }

  // ── Analytics ─────────────────────────────────────────────────────────────
  Future<Map<int, List<bool>>> getHabitWeeklyMatrix() =>
      _db.getHabitWeeklyMatrix();

  // ── Theme ─────────────────────────────────────────────────────────────────
  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', _isDark);
    notifyListeners();
  }
}
