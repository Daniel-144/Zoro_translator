// lib/screens/progress_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'providers/app_provider.dart';
import 'app_theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _anim;
  int _selectedDayIndex = 6; // today

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _anim =
        CurvedAnimation(parent: _animController, curve: Curves.easeInOutCubic);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final cs = Theme.of(context).colorScheme;

    final weeklyEntries = provider.weeklyData.entries.toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _sectionLabel('ANALYTICS', cs),
              const SizedBox(height: 14),

              // ── Date strip ──
              _DateStrip(
                weeklyData: provider.weeklyData,
                selectedIndex: _selectedDayIndex,
                onSelect: (i) => setState(() => _selectedDayIndex = i),
                isDark: isDark,
              ),
              const SizedBox(height: 18),

              // ── Bar chart ──
              _ChartCard(
                title: 'WEEKLY COMPLETION',
                isDark: isDark,
                child: _buildBarChart(weeklyEntries, isDark, _anim),
              ),
              const SizedBox(height: 14),

              // ── Insight grid ──
              _InsightGrid(provider: provider, isDark: isDark),
              const SizedBox(height: 14),

              // ── Line chart per-habit ──
              _ChartCard(
                title: 'HABIT BREAKDOWN',
                isDark: isDark,
                child: FutureBuilder<Map<int, List<bool>>>(
                  future: provider.getHabitWeeklyMatrix(),
                  builder: (_, snap) {
                    if (!snap.hasData || snap.data!.isEmpty) {
                      return SizedBox(
                        height: 160,
                        child: Center(
                          child: Text(
                            'Add habits to see breakdown',
                            style: GoogleFonts.exo2(
                                fontSize: 13,
                                color: cs.onSurface.withOpacity(0.4)),
                          ),
                        ),
                      );
                    }
                    return _buildLineChart(
                        snap.data!,
                        provider.habits.map((h) {
                          try {
                            return Color(int.parse(
                                h.colorHex.replaceFirst('#', '0xFF')));
                          } catch (_) {
                            return AppColors.primary;
                          }
                        }).toList(),
                        isDark,
                        _anim);
                  },
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(List<MapEntry<String, double>> entries, bool isDark,
      Animation<double> anim) {
    if (entries.isEmpty) return const SizedBox(height: 160);
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => SizedBox(
        height: 160,
        child: BarChart(
          BarChartData(
            maxY: 100,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (_) => FlLine(
                color:
                    isDark ? const Color(0x0DFFFFFF) : const Color(0x0D000000),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (x, _) => Text(
                    days[x.toInt() % 7],
                    style: GoogleFonts.exo2(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF5A6480)
                            : const Color(0xFF9CA3AF)),
                  ),
                ),
              ),
            ),
            barGroups: entries.asMap().entries.map((e) {
              final val = (e.value.value * anim.value).clamp(0.0, 100.0);
              return BarChartGroupData(
                x: e.key,
                barRods: [
                  BarChartRodData(
                    toY: val,
                    width: 22,
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.3)
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildLineChart(Map<int, List<bool>> matrix, List<Color> colors,
      bool isDark, Animation<double> anim) {
    final entries = matrix.entries.toList();
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => SizedBox(
        height: 160,
        child: LineChart(
          LineChartData(
            minY: -0.1,
            maxY: 1.3,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 0.5,
              getDrawingHorizontalLine: (_) => FlLine(
                color:
                    isDark ? const Color(0x0DFFFFFF) : const Color(0x0D000000),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (x, _) {
                    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    return Text(days[x.toInt() % 7],
                        style: GoogleFonts.exo2(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF5A6480)
                                : const Color(0xFF9CA3AF)));
                  },
                ),
              ),
            ),
            lineBarsData: entries.asMap().entries.map((e) {
              final color =
                  colors.length > e.key ? colors[e.key] : AppColors.primary;
              return LineChartBarData(
                spots: e.value.value
                    .asMap()
                    .entries
                    .map((pt) => FlSpot(
                        pt.key.toDouble(), (pt.value ? 1.0 : 0.0) * anim.value))
                    .toList(),
                isCurved: true,
                color: color,
                barWidth: 2,
                dotData: FlDotData(
                    show: true,
                    getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 3,
                        color: color,
                        strokeWidth: 1.5,
                        strokeColor: Colors.white)),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, ColorScheme cs) => Text(
        text,
        style: GoogleFonts.exo2(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: cs.onSurface.withOpacity(0.5)),
      );
}

// ── Date Strip ─────────────────────────────────────────────────────────────
class _DateStrip extends StatelessWidget {
  final Map<String, double> weeklyData;
  final int selectedIndex;
  final Function(int) onSelect;
  final bool isDark;
  const _DateStrip(
      {required this.weeklyData,
      required this.selectedIndex,
      required this.onSelect,
      required this.isDark});

  @override
  Widget build(BuildContext context) {
    final days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = DateTime.now().subtract(Duration(days: 6 - i));
          final isSelected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? const Color(0xFF111827) : Colors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark
                            ? const Color(0x12FFFFFF)
                            : const Color(0x12000000))),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 16)
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(days[d.weekday - 1],
                      style: GoogleFonts.exo2(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: isSelected
                              ? Colors.white70
                              : (isDark
                                  ? const Color(0xFF5A6480)
                                  : const Color(0xFF9CA3AF)))),
                  const SizedBox(height: 4),
                  Text('${d.day}',
                      style: GoogleFonts.rajdhani(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Chart Card ─────────────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;
  const _ChartCard(
      {required this.title, required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? const Color(0x12FFFFFF) : const Color(0x12000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.exo2(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.45))),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ── Insight Grid ───────────────────────────────────────────────────────────
class _InsightGrid extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _InsightGrid({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final insights = [
      {
        'icon': '📈',
        'label': 'AVG RATE',
        'value': '${provider.avgCompletionRate.round()}%',
        'color': AppColors.primary
      },
      {
        'icon': '🏆',
        'label': 'BEST DAY',
        'value': provider.bestDayOfWeek,
        'color': AppColors.accent
      },
      {
        'icon': '⚠️',
        'label': 'WEAKEST',
        'value': provider.weakestHabit,
        'color': AppColors.danger
      },
      {
        'icon': '🔥',
        'label': 'STREAK',
        'value': '${provider.stats.currentStreak}d',
        'color': const Color(0xFFF87171)
      },
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.8,
      children: insights
          .map((ins) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111827) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: isDark
                          ? const Color(0x12FFFFFF)
                          : const Color(0x12000000)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Text(ins['icon'] as String,
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(ins['label'] as String,
                              style: GoogleFonts.exo2(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.45)))),
                    ]),
                    Text(ins['value'] as String,
                        style: GoogleFonts.rajdhani(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: ins['color'] as Color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ))
          .toList(),
    );
  }
}
