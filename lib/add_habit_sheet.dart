// lib/widgets/add_habit_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'providers/app_provider.dart';
import 'models/habit.dart';
import 'app_theme.dart';

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final _nameController = TextEditingController();
  String _selectedEmoji = '🎯';
  String _selectedColor = '#7C5CFF';
  String _selectedCategory = 'General';
  bool _saving = false;

  final _emojis = [
    '🎯',
    '🧘',
    '📚',
    '💪',
    '🏃',
    '💧',
    '✍️',
    '🌙',
    '🎵',
    '🍎',
    '🧠',
    '⚔️',
    '🌿',
    '❤️',
    '🏋️'
  ];
  final _colors = [
    '#7C5CFF',
    '#00D4FF',
    '#22C55E',
    '#F59E0B',
    '#F87171',
    '#A78BFA',
    '#34D399',
    '#60A5FA',
  ];
  final _categories = [
    'General',
    'Intelligence',
    'Fitness',
    'Well-being',
    'Health',
    'Discipline'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Give your habit a name!', style: GoogleFonts.exo2()),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    setState(() => _saving = true);
    final habit = Habit(
      name: name,
      icon: _selectedEmoji,
      colorHex: _selectedColor,
      category: _selectedCategory,
      targetCount: 1,
      createdAt: DateTime.now().toIso8601String(),
    );
    await context.read<AppProvider>().addHabit(habit);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
            top: BorderSide(
                color: isDark
                    ? const Color(0x20FFFFFF)
                    : const Color(0x20000000))),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2A3550)
                      : const Color(0xFFE2E5EF),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('NEW HABIT',
                style: GoogleFonts.rajdhani(
                    fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 18),

            // Name input
            TextField(
              controller: _nameController,
              autofocus: true,
              style: GoogleFonts.exo2(fontSize: 15),
              decoration: const InputDecoration(hintText: 'Habit name...'),
            ),
            const SizedBox(height: 18),

            // Emoji picker
            _label('CHOOSE ICON', cs),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((e) {
                final selected = e == _selectedEmoji;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEmoji = e),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withOpacity(0.2)
                          : (isDark
                              ? const Color(0xFF1A2235)
                              : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              selected ? AppColors.primary : Colors.transparent,
                          width: 1.5),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: AppColors.primary.withOpacity(0.25),
                                  blurRadius: 10)
                            ]
                          : null,
                    ),
                    child: Center(
                        child: Text(e, style: const TextStyle(fontSize: 22))),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Color picker
            _label('ACCENT COLOR', cs),
            const SizedBox(height: 10),
            Row(
              children: _colors.map((hex) {
                Color c;
                try {
                  c = Color(int.parse(hex.replaceFirst('#', '0xFF')));
                } catch (_) {
                  c = AppColors.primary;
                }
                final selected = hex == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    width: selected ? 34 : 28,
                    height: selected ? 34 : 28,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: selected ? Colors.white : Colors.transparent,
                          width: 2.5),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: c.withOpacity(0.5), blurRadius: 12)
                            ]
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Category
            _label('CATEGORY', cs),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final selected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : (isDark
                              ? const Color(0xFF1A2235)
                              : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: AppColors.primary.withOpacity(0.35),
                                  blurRadius: 10)
                            ]
                          : null,
                    ),
                    child: Text(cat,
                        style: GoogleFonts.exo2(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : cs.onSurface.withOpacity(0.6))),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Add button
            GestureDetector(
              onTap: _saving ? null : _save,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF5B8AF0)]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Center(
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text('ADD HABIT ⚡',
                          style: GoogleFonts.rajdhani(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text('Cancel',
                    style: GoogleFonts.exo2(
                        fontSize: 13, color: cs.onSurface.withOpacity(0.4))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, ColorScheme cs) => Text(
        text,
        style: GoogleFonts.exo2(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: cs.onSurface.withOpacity(0.45)),
      );
}
