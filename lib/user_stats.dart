// lib/models/user_stats.dart
class UserStats {
  final int totalXp;
  final int currentLevel;
  final int currentStreak;
  final int longestStreak;
  final String? lastActiveDate;
  final int totalHabitsDone;
  final int totalJournalEntries;

  const UserStats({
    required this.totalXp,
    required this.currentLevel,
    required this.currentStreak,
    required this.longestStreak,
    this.lastActiveDate,
    required this.totalHabitsDone,
    required this.totalJournalEntries,
  });

  int get xpForNextLevel => currentLevel * 2000;
  int get xpProgress => totalXp % 2000;
  double get levelProgress => xpProgress / xpForNextLevel.toDouble();

  String get levelName {
    const names = [
      'NOVICE',
      'STUDENT',
      'APPRENTICE',
      'DISCIPLE',
      'FIGHTER',
      'ELITE',
      'WARRIOR',
      'MASTER',
      'LEGEND',
      'MYTHIC'
    ];
    final idx = (currentLevel - 1).clamp(0, names.length - 1);
    return names[idx];
  }

  Map<String, dynamic> toMap() => {
        'total_xp': totalXp,
        'current_level': currentLevel,
        'current_streak': currentStreak,
        'longest_streak': longestStreak,
        'last_active_date': lastActiveDate,
        'total_habits_done': totalHabitsDone,
        'total_journal_entries': totalJournalEntries,
      };

  factory UserStats.fromMap(Map<String, dynamic> map) => UserStats(
        totalXp: map['total_xp'] as int? ?? 0,
        currentLevel: map['current_level'] as int? ?? 1,
        currentStreak: map['current_streak'] as int? ?? 0,
        longestStreak: map['longest_streak'] as int? ?? 0,
        lastActiveDate: map['last_active_date'] as String?,
        totalHabitsDone: map['total_habits_done'] as int? ?? 0,
        totalJournalEntries: map['total_journal_entries'] as int? ?? 0,
      );

  UserStats copyWith({
    int? totalXp,
    int? currentLevel,
    int? currentStreak,
    int? longestStreak,
    String? lastActiveDate,
    int? totalHabitsDone,
    int? totalJournalEntries,
  }) {
    return UserStats(
      totalXp: totalXp ?? this.totalXp,
      currentLevel: currentLevel ?? this.currentLevel,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      totalHabitsDone: totalHabitsDone ?? this.totalHabitsDone,
      totalJournalEntries: totalJournalEntries ?? this.totalJournalEntries,
    );
  }
}
