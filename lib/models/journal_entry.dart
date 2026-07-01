// lib/models/journal_entry.dart
class JournalEntry {
  final int? id;
  final String entryDate;
  final String content;
  final int mood;
  final int xpEarned;
  final String createdAt;

  const JournalEntry({
    this.id,
    required this.entryDate,
    required this.content,
    this.mood = 3,
    this.xpEarned = 20,
    required this.createdAt,
  });

  JournalEntry copyWith({
    int? id,
    String? entryDate,
    String? content,
    int? mood,
    int? xpEarned,
    String? createdAt,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      entryDate: entryDate ?? this.entryDate,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      xpEarned: xpEarned ?? this.xpEarned,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'entry_date': entryDate,
        'content': content,
        'mood': mood,
        'xp_earned': xpEarned,
        'created_at': createdAt,
      };

  factory JournalEntry.fromMap(Map<String, dynamic> map) => JournalEntry(
        id: map['id'] as int?,
        entryDate: map['entry_date'] as String,
        content: map['content'] as String,
        mood: map['mood'] as int? ?? 3,
        xpEarned: map['xp_earned'] as int? ?? 20,
        createdAt: map['created_at'] as String,
      );

  String get moodEmoji {
    switch (mood) {
      case 1:
        return '😞';
      case 2:
        return '😐';
      case 3:
        return '🙂';
      case 4:
        return '😊';
      case 5:
        return '🔥';
      default:
        return '🙂';
    }
  }
}
