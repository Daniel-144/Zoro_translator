// lib/models/habit_log.dart
class HabitLog {
  final int? id;
  final int habitId;
  final String logDate;
  final int completedCount;
  final bool isDone;
  final int xpEarned;

  const HabitLog({
    this.id,
    required this.habitId,
    required this.logDate,
    this.completedCount = 0,
    this.isDone = false,
    this.xpEarned = 0,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'log_date': logDate,
        'completed_count': completedCount,
        'is_done': isDone ? 1 : 0,
        'xp_earned': xpEarned,
      };

  factory HabitLog.fromMap(Map<String, dynamic> map) => HabitLog(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int,
        logDate: map['log_date'] as String,
        completedCount: map['completed_count'] as int? ?? 0,
        isDone: (map['is_done'] as int? ?? 0) == 1,
        xpEarned: map['xp_earned'] as int? ?? 0,
      );
}
