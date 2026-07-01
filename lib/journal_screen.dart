// lib/screens/journal_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/journal_entry.dart';
import '../app_theme.dart';
import '../widgets/xp_overlay.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _controller = TextEditingController();
  int _selectedMood = 3;
  bool _saving = false;
  bool _hasTodayEntry = false;

  final _moods = ['😞', '😐', '🙂', '😊', '🔥'];

  @override
  void initState() {
    super.initState();
    _checkTodayEntry();
  }

  Future<void> _checkTodayEntry() async {
    final provider = context.read<AppProvider>();
    final entry = await provider.getTodayEntry();
    if (entry != null && mounted) {
      setState(() {
        _hasTodayEntry = true;
        _controller.text = entry.content;
        _selectedMood = entry.mood;
      });
    }
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Write something first! ✍️', style: GoogleFonts.exo2()),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    setState(() => _saving = true);
    final provider = context.read<AppProvider>();
    await provider.saveJournalEntry(text, _selectedMood);
    if (mounted) {
      setState(() {
        _saving = false;
        _hasTodayEntry = true;
      });
      XpOverlay.show(context, '+20 XP ✦');
    }
  }

  Future<void> _deleteEntry(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete entry?',
            style: GoogleFonts.rajdhani(fontWeight: FontWeight.w700)),
        content: Text('This cannot be undone.',
            style: GoogleFonts.exo2(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Delete', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      context.read<AppProvider>().deleteJournalEntry(id);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final cs = Theme.of(context).colorScheme;
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());
    final entries = provider.journalEntries;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('DAILY REFLECTION',
                    style: GoogleFonts.exo2(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: cs.onSurface.withOpacity(0.5))),
                const SizedBox(height: 14),

                // ── Entry card ──
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF111827) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark
                            ? const Color(0x12FFFFFF)
                            : const Color(0x12000000)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(today.toUpperCase(),
                              style: GoogleFonts.exo2(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: cs.onSurface.withOpacity(0.4))),
                          if (_hasTodayEntry)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('✓ Saved',
                                  style: GoogleFonts.exo2(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accent)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Mood picker
                      Row(
                        children: _moods.asMap().entries.map((e) {
                          final isSelected = _selectedMood == e.key + 1;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedMood = e.key + 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.transparent),
                              ),
                              child: Text(e.value,
                                  style: TextStyle(
                                      fontSize: isSelected ? 22 : 18)),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Text area
                      TextField(
                        controller: _controller,
                        maxLines: 6,
                        style: GoogleFonts.exo2(fontSize: 14, height: 1.7),
                        decoration: InputDecoration(
                          hintText:
                              'How was your training today? What did you learn? What will you improve tomorrow?',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF1A2235)
                              : const Color(0xFFF3F4F6),
                          hintStyle: GoogleFonts.exo2(
                              fontSize: 13,
                              color: cs.onSurface.withOpacity(0.35),
                              height: 1.7),
                          contentPadding: const EdgeInsets.all(14),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Save button
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _saving ? null : _save,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.primary.withOpacity(0.4),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4))
                              ],
                            ),
                            child: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : Text(
                                    'SAVE ENTRY ✦',
                                    style: GoogleFonts.rajdhani(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 1),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Past entries ──
                Text('PAST ENTRIES',
                    style: GoogleFonts.exo2(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: cs.onSurface.withOpacity(0.5))),
                const SizedBox(height: 12),

                if (entries.isEmpty)
                  _EmptyJournal(isDark: isDark)
                else
                  ...entries.map((e) => _JournalEntryCard(
                        entry: e,
                        isDark: isDark,
                        onDelete: () => _deleteEntry(e.id!),
                      )),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty Journal State ────────────────────────────────────────────────────
class _EmptyJournal extends StatelessWidget {
  final bool isDark;
  const _EmptyJournal({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Text('📖', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 16),
          Text('Your story starts here',
              style: GoogleFonts.rajdhani(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
          const SizedBox(height: 8),
          Text(
            'Write your first entry above.\nEvery entry earns +20 XP.',
            textAlign: TextAlign.center,
            style: GoogleFonts.exo2(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                height: 1.7),
          ),
        ],
      ),
    );
  }
}

// ── Journal Entry Card ─────────────────────────────────────────────────────
class _JournalEntryCard extends StatelessWidget {
  final JournalEntry entry;
  final bool isDark;
  final VoidCallback onDelete;
  const _JournalEntryCard(
      {required this.entry, required this.isDark, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    String displayDate = entry.entryDate;
    try {
      final dt = DateTime.parse(entry.entryDate);
      displayDate = DateFormat('MMM d, yyyy').format(dt);
    } catch (_) {}

    return Dismissible(
      key: Key('journal_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: AppColors.danger.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false; // Let provider handle removal
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  isDark ? const Color(0x12FFFFFF) : const Color(0x12000000)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 3, color: AppColors.primary),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(displayDate.toUpperCase(),
                                style: GoogleFonts.exo2(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.4))),
                            const Spacer(),
                            Text(entry.moodEmoji,
                                style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.content,
                          style: GoogleFonts.exo2(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.7),
                              height: 1.6),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
