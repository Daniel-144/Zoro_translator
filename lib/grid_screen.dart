// lib/screens/grid_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class GridScreen extends StatelessWidget {
  const GridScreen({super.key});

  Color _cellColor(double pct, bool isDark) {
    if (pct <= 0)
      return isDark ? const Color(0xFF161D2E) : const Color(0xFFE2E8F0);
    if (pct <= 25)
      return isDark ? const Color(0xFF1A3A1A) : const Color(0xFFBBF7D0);
    if (pct <= 50)
      return isDark ? const Color(0xFF1E5C1E) : const Color(0xFF86EFAC);
    if (pct <= 75) return const Color(0xFF22863A);
    return const Color(0xFF2EA84A);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final cs = Theme.of(context).colorScheme;
    final gridData = provider.gridData;

    // Build sorted list of 182 days
    final today = DateTime.now();
    final days = List.generate(182, (i) {
      final d = today.subtract(Duration(days: 181 - i));
      final key = DateFormat('yyyy-MM-dd').format(d);
      return MapEntry(d, gridData[key] ?? 0.0);
    });

    // Group into weeks for column display
    final weeks = <List<MapEntry<DateTime, double>>>[];
    for (int i = 0; i < days.length; i += 7) {
      weeks.add(days.sublist(i, (i + 7).clamp(0, days.length)));
    }

    final stats = provider.stats;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text('CONSISTENCY MAP',
                  style: GoogleFonts.exo2(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: cs.onSurface.withOpacity(0.5))),
              const SizedBox(height: 6),
              Text('Last 26 weeks · each cell = 1 day',
                  style: GoogleFonts.exo2(
                      fontSize: 11, color: cs.onSurface.withOpacity(0.35))),
              const SizedBox(height: 16),

              // ── Month labels ──
              _MonthLabels(weeks: weeks, isDark: isDark),
              const SizedBox(height: 6),

              // ── Grid ──
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: weeks.map((week) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: Column(
                        children: week.map((entry) {
                          return Tooltip(
                            message:
                                '${DateFormat('MMM d').format(entry.key)} · ${entry.value.round()}%',
                            child: Container(
                              width: 14,
                              height: 14,
                              margin: const EdgeInsets.only(bottom: 3),
                              decoration: BoxDecoration(
                                color: _cellColor(entry.value, isDark),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // ── Legend ──
              Row(
                children: [
                  Text('Less',
                      style: GoogleFonts.exo2(
                          fontSize: 11, color: cs.onSurface.withOpacity(0.35))),
                  const SizedBox(width: 8),
                  ...[0.0, 20.0, 50.0, 75.0, 100.0].map((pct) => Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                            color: _cellColor(pct, isDark),
                            borderRadius: BorderRadius.circular(2)),
                      )),
                  const SizedBox(width: 5),
                  Text('More',
                      style: GoogleFonts.exo2(
                          fontSize: 11, color: cs.onSurface.withOpacity(0.35))),
                ],
              ),
              const SizedBox(height: 20),

              // ── Summary stats ──
              Container(
                padding: const EdgeInsets.all(20),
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
                    Text('SUMMARY',
                        style: GoogleFonts.exo2(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: cs.onSurface.withOpacity(0.45))),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatPill(
                            value: '${stats.totalHabitsDone}',
                            label: 'Total Done',
                            color: AppColors.primary),
                        _StatPill(
                            value: '${stats.longestStreak}d',
                            label: 'Best Streak',
                            color: AppColors.accent),
                        _StatPill(
                            value: '${stats.currentStreak}d',
                            label: 'Now',
                            color: const Color(0xFFF87171)),
                      ],
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _MonthLabels extends StatelessWidget {
  final List<List<MapEntry<DateTime, double>>> weeks;
  final bool isDark;
  const _MonthLabels({required this.weeks, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final labels = <Widget>[];
    String? lastMonth;
    for (final week in weeks) {
      final month = DateFormat('MMM').format(week.first.key);
      if (month != lastMonth) {
        labels.add(SizedBox(
          width: 17,
          child: Text(month,
              style: GoogleFonts.exo2(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.35))),
        ));
        lastMonth = month;
      } else {
        labels.add(const SizedBox(width: 17));
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: labels),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatPill(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.rajdhani(
                fontSize: 26, fontWeight: FontWeight.w700, color: color)),
        Text(label,
            style: GoogleFonts.exo2(
                fontSize: 10,
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
      ],
    );
  }
}
