// lib/models/habit.dart
class Habit {
  final int? id;
  final String name;
  final String icon;
  final String colorHex;
  final String category;
  final int targetCount;
  final String createdAt;
  final bool isActive;

  // Runtime-only fields (not stored in DB, populated by joining logs)
  final bool isDoneToday;
  final int progressToday;

  const Habit({
    this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
    this.category = 'General',
    this.targetCount = 1,
    required this.createdAt,
    this.isActive = true,
    this.isDoneToday = false,
    this.progressToday = 0,
  });

  Habit copyWith({
    int? id,
    String? name,
    String? icon,
    String? colorHex,
    String? category,
    int? targetCount,
    String? createdAt,
    bool? isActive,
    bool? isDoneToday,
    int? progressToday,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      category: category ?? this.category,
      targetCount: targetCount ?? this.targetCount,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      isDoneToday: isDoneToday ?? this.isDoneToday,
      progressToday: progressToday ?? this.progressToday,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'icon': icon,
        'color_hex': colorHex,
        'category': category,
        'target_count': targetCount,
        'created_at': createdAt,
        'is_active': isActive ? 1 : 0,
      };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
        id: map['id'] as int?,
        name: map['name'] as String,
        icon: map['icon'] as String,
        colorHex: map['color_hex'] as String,
        category: map['category'] as String? ?? 'General',
        targetCount: map['target_count'] as int? ?? 1,
        createdAt: map['created_at'] as String,
        isActive: (map['is_active'] as int? ?? 1) == 1,
      );
}
