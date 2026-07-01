// lib/screens/challenge_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'providers/app_provider.dart';
import 'app_theme.dart';
import 'dart:math' as math;

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _controller.forward();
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
    final catData = provider.categoryData;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text('60-DAY RADAR',
                  style: GoogleFonts.exo2(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: cs.onSurface.withOpacity(0.5))),
              const SizedBox(height: 4),
              Text('Your power across all disciplines',
                  style: GoogleFonts.exo2(
                      fontSize: 12, color: cs.onSurface.withOpacity(0.4))),
              const SizedBox(height: 24),

              // ── Radar chart ──
              Center(
                child: AnimatedBuilder(
                  animation: _anim,
                  builder: (_, __) => SizedBox(
                    width: 280,
                    height: 280,
                    child: RadarChart(
                      RadarChartData(
                        dataSets: [
                          RadarDataSet(
                            dataEntries: catData.map((c) {
                              final val = (c['value'] as double) * _anim.value;
                              return RadarEntry(value: val.clamp(0, 100));
                            }).toList(),
                            fillColor: AppColors.primary.withOpacity(0.2),
                            borderColor: AppColors.primary,
                            borderWidth: 2,
                            entryRadius: 4,
                          ),
                        ],
                        radarShape: RadarShape.polygon,
                        radarBackgroundColor: Colors.transparent,
                        borderData: FlBorderData(show: false),
                        radarBorderData:
                            const BorderSide(color: Colors.transparent),
                        gridBorderData: BorderSide(
                            color: isDark
                                ? const Color(0x14FFFFFF)
                                : const Color(0x14000000),
                            width: 1),
                        tickCount: 4,
                        ticksTextStyle: const TextStyle(fontSize: 0),
                        tickBorderData: BorderSide(
                            color: isDark
                                ? const Color(0x0AFFFFFF)
                                : const Color(0x0A000000)),
                        getTitle: (index, angle) {
                          final cat = catData[index];
                          return RadarChartTitle(
                            text: '${cat['icon']} ${cat['name']}',
                            angle: 0,
                            positionPercentageOffset: 0.15,
                          );
                        },
                        titleTextStyle: GoogleFonts.exo2(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withOpacity(0.6),
                        ),
                      ),
                      swapAnimationDuration: Duration.zero,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Category cards ──
              Text('POWER BREAKDOWN',
                  style: GoogleFonts.exo2(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: cs.onSurface.withOpacity(0.45))),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: catData
                    .map((cat) => _CatCard(
                          icon: cat['icon'] as String,
                          name: cat['name'] as String,
                          value: (cat['value'] as double).round(),
                          color: cat['color'] as Color,
                          isDark: isDark,
                          animValue: _anim,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),

              // ── Download report btn ──
              _DownloadBtn(isDark: isDark),
            ]),
          ),
        ),
      ],
    );
  }
}

class _CatCard extends StatelessWidget {
  final String icon, name;
  final int value;
  final Color color;
  final bool isDark;
  final Animation<double> animValue;
  const _CatCard(
      {required this.icon,
      required this.name,
      required this.value,
      required this.color,
      required this.isDark,
      required this.animValue});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animValue,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  isDark ? const Color(0x12FFFFFF) : const Color(0x12000000)),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(name,
                      style: GoogleFonts.exo2(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.55))),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: (value / 100.0 * animValue.value).clamp(0.0, 1.0),
                      minHeight: 3,
                      backgroundColor: isDark
                          ? const Color(0xFF1A2235)
                          : const Color(0xFFE2E5EF),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(value * animValue.value).round()}%',
              style: GoogleFonts.rajdhani(
                  fontSize: 16, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _DownloadBtn extends StatefulWidget {
  final bool isDark;
  const _DownloadBtn({required this.isDark});

  @override
  State<_DownloadBtn> createState() => _DownloadBtnState();
}

class _DownloadBtnState extends State<_DownloadBtn> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _saved = true);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _saved = false);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📊 Report exported!', style: GoogleFonts.exo2()),
            backgroundColor: AppColors.accent,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _saved
                ? [AppColors.accent, AppColors.accent]
                : [AppColors.primary, AppColors.secondary],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: (_saved ? AppColors.accent : AppColors.primary)
                    .withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_saved ? Icons.check : Icons.download_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              _saved ? 'REPORT SAVED' : 'DOWNLOAD REPORT',
              style: GoogleFonts.rajdhani(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}
