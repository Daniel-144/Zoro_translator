// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'providers/app_provider.dart';
import 'models/habit.dart';
import 'app_theme.dart';
import 'add_habit_sheet.dart';
import 'widgets/xp_overlay.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _ringController;
  late Animation<double> _ringAnimation;
  final List<String> _quotes = [
    'I don\'t care what obstacles are in the way — I will surpass them all.',
    'முயற்சி திருவினை ஆக்கும் — Effort transforms fate into fortune.',
    'A small daily improvement is better than a rare, drastic one.',
    'Discipline is doing what needs to be done, even when you don\'t want to.',
    'The one who persists beyond exhaustion finds their true limit.',
    'Consistency is the bridge between goals and accomplishment.',
  ];
  int _quoteIndex = 0;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _ringAnimation = CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeInOutCubic,
    );
    _ringController.forward();
    // Rotate quote every 8s
    Future.delayed(const Duration(seconds: 8), _rotateQuote);
  }

  void _rotateQuote() {
    if (!mounted) return;
    setState(() => _quoteIndex = (_quoteIndex + 1) % _quotes.length);
    Future.delayed(const Duration(seconds: 8), _rotateQuote);
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final cs = Theme.of(context).colorScheme;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── Level bar ──
                  _LevelBar(stats: provider.stats, isDark: isDark),
                  const SizedBox(height: 18),

                  // ── Hero stats row ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Progress ring
                      _ProgressRingCard(
                        animation: _ringAnimation,
                        percent: provider.todayPercent,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      // Streak + Done
                      Expanded(
                        child: Column(
                          children: [
                            _MiniStatCard(
                              label: '🔥 Streak',
                              value: '${provider.stats.currentStreak} Days',
                              color: const Color(0xFFF87171),
                              isDark: isDark,
                            ),
                            const SizedBox(height: 10),
                            _MiniStatCard(
                              label: '✅ Done',
                              value:
                                  '${provider.completedToday} / ${provider.habits.length}',
                              color: AppColors.accent,
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ── Section header ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "TODAY'S TRAINING",
                        style: GoogleFonts.exo2(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: cs.onSurface.withOpacity(0.5),
                        ),
                      ),
                      _StreakBadge(streak: provider.stats.currentStreak),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ── Habit list ──
                  if (provider.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (provider.habits.isEmpty)
                    _EmptyHabitsState(isDark: isDark)
                  else
                    ...provider.habits.map((h) => _HabitCard(
                          habit: h,
                          isDark: isDark,
                          onComplete: () => _handleComplete(context, h),
                        )),

                  const SizedBox(height: 20),

                  // ── Quote ──
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: _QuoteCard(
                      key: ValueKey(_quoteIndex),
                      quote: _quotes[_quoteIndex],
                      isDark: isDark,
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),

        // FAB
        Positioned(
          bottom: 90,
          right: 20,
          child: _ZoroFab(onPressed: () => _openAddHabit(context)),
        ),
      ],
    );
  }

  Future<void> _handleComplete(BuildContext context, Habit habit) async {
    if (habit.isDoneToday) return;
    final provider = context.read<AppProvider>();
    await provider.completeHabit(habit.id!);
    if (!mounted) return;

    // Show XP overlay
    XpOverlay.show(context, '+50 XP ⚡');

    // Level up message
    if (provider.levelUpMessage != null) {
      _showLevelUp(context, provider.levelUpMessage!);
      provider.clearLevelUp();
    }
  }

  void _showLevelUp(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: AppColors.primary.withOpacity(0.3), blurRadius: 40)
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                message,
                style: GoogleFonts.rajdhani(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    });
  }

  void _openAddHabit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddHabitSheet(),
    );
  }
}

// ── Level Bar ──────────────────────────────────────────────────────────────
class _LevelBar extends StatelessWidget {
  final dynamic stats;
  final bool isDark;
  const _LevelBar({required this.stats, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ).createShader(bounds),
              child: Text(
                '⚡ ${stats.levelName}',
                style: GoogleFonts.rajdhani(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              'LVL ${stats.currentLevel} · ${stats.totalXp} XP',
              style: GoogleFonts.shareTechMono(
                  fontSize: 11,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: stats.levelProgress.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor:
                isDark ? const Color(0xFF1A2235) : const Color(0xFFE2E5EF),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

// ── Progress Ring Card ─────────────────────────────────────────────────────
class _ProgressRingCard extends StatelessWidget {
  final Animation<double> animation;
  final double percent;
  final bool isDark;
  const _ProgressRingCard(
      {required this.animation, required this.percent, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? const Color(0x12FFFFFF) : const Color(0x12000000)),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, __) => CustomPaint(
          size: const Size(88, 88),
          painter: _RingPainter(
            progress: percent * animation.value,
            isDark: isDark,
          ),
          child: SizedBox(
            width: 88,
            height: 88,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(percent * 100 * animation.value).round()}%',
                  style: GoogleFonts.rajdhani(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  'TODAY',
                  style: GoogleFonts.exo2(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.4),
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

class _RingPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  _RingPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final trackPaint = Paint()
      ..color = isDark ? const Color(0xFF1A2235) : const Color(0xFFE2E5EF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..shader = const SweepGradient(
          colors: [AppColors.primary, AppColors.secondary],
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ── Mini Stat Card ─────────────────────────────────────────────────────────
class _MiniStatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool isDark;
  const _MiniStatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? const Color(0x12FFFFFF) : const Color(0x12000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.exo2(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.45))),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.rajdhani(
                  fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

// ── Streak Badge ───────────────────────────────────────────────────────────
class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: GoogleFonts.rajdhani(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF87171),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Habit Card ─────────────────────────────────────────────────────────────
class _HabitCard extends StatefulWidget {
  final Habit habit;
  final bool isDark;
  final VoidCallback onComplete;
  const _HabitCard(
      {required this.habit, required this.isDark, required this.onComplete});

  @override
  State<_HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<_HabitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnim = Tween<double>(begin: 1, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get habitColor {
    try {
      return Color(int.parse(widget.habit.colorHex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.habit;
    final done = h.isDoneToday;
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        if (!done) widget.onComplete();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (_, child) =>
            Transform.scale(scale: _scaleAnim.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: done
                ? AppColors.accent.withOpacity(0.06)
                : (widget.isDark ? const Color(0xFF111827) : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: done
                  ? AppColors.accent.withOpacity(0.3)
                  : (widget.isDark
                      ? const Color(0x12FFFFFF)
                      : const Color(0x12000000)),
            ),
            boxShadow: done
                ? [
                    BoxShadow(
                        color: AppColors.accent.withOpacity(0.1),
                        blurRadius: 16)
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: habitColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: habitColor.withOpacity(0.3)),
                ),
                child: Center(
                    child: Text(h.icon, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 14),
              // Name + progress
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.name,
                      style: GoogleFonts.exo2(
                          fontSize: 15, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 800),
                              height: 4,
                              decoration: BoxDecoration(
                                color: widget.isDark
                                    ? const Color(0xFF1A2235)
                                    : const Color(0xFFE2E5EF),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                widthFactor: done ? 1.0 : 0.0,
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: done ? AppColors.accent : habitColor,
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: done
                                        ? [
                                            BoxShadow(
                                                color: AppColors.accent
                                                    .withOpacity(0.5),
                                                blurRadius: 6)
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          done ? '100%' : '0%',
                          style: GoogleFonts.shareTechMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: done ? AppColors.accent : habitColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Complete button
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: done ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: done
                        ? AppColors.accent
                        : (widget.isDark
                            ? const Color(0x20FFFFFF)
                            : const Color(0x20000000)),
                    width: 1.5,
                  ),
                  boxShadow: done
                      ? [
                          BoxShadow(
                              color: AppColors.accent.withOpacity(0.4),
                              blurRadius: 12)
                        ]
                      : null,
                ),
                child: Icon(Icons.check,
                    size: 18,
                    color: done
                        ? Colors.white
                        : (widget.isDark
                            ? const Color(0x40FFFFFF)
                            : const Color(0x40000000))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────────────
class _EmptyHabitsState extends StatelessWidget {
  final bool isDark;
  const _EmptyHabitsState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text('⚔️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            'Your dojo awaits',
            style: GoogleFonts.rajdhani(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first habit\nand begin your training arc.',
            textAlign: TextAlign.center,
            style: GoogleFonts.exo2(
                fontSize: 13,
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
                height: 1.7),
          ),
        ],
      ),
    );
  }
}

// ── Quote Card ─────────────────────────────────────────────────────────────
class _QuoteCard extends StatelessWidget {
  final String quote;
  final bool isDark;
  const _QuoteCard({super.key, required this.quote, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.secondary.withOpacity(0.05)
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"$quote"',
            style: GoogleFonts.exo2(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                height: 1.7),
          ),
          const SizedBox(height: 10),
          Text(
            '— ZORO WISDOM',
            style: GoogleFonts.exo2(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

// ── Zoro FAB ───────────────────────────────────────────────────────────────
class _ZoroFab extends StatelessWidget {
  final VoidCallback onPressed;
  const _ZoroFab({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 2),
            const BoxShadow(
                color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
    );
  }
}
