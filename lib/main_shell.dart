// lib/main_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/app_provider.dart';
import 'home_screen.dart';
import 'progress_screen.dart';
import 'grid_screen.dart';
import 'challenge_screen.dart';
import 'journal_screen.dart';
import 'app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _screens = [
    HomeScreen(),
    ProgressScreen(),
    GridScreen(),
    ChallengeScreen(),
    JournalScreen(),
  ];

  static const _labels = ['Home', 'Progress', 'Grid', 'Challenge', 'Journal'];
  static const _icons = [
    Icons.home_rounded,
    Icons.show_chart_rounded,
    Icons.grid_view_rounded,
    Icons.star_rounded,
    Icons.book_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final cs = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarColor: Colors.transparent,
    ));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──
            _TopBar(
              selectedIndex: _selectedIndex,
              isDark: isDark,
              onThemeToggle: provider.toggleTheme,
              stats: provider.stats,
            ),

            // ── Screen content ──
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _screens,
              ),
            ),
          ],
        ),
      ),

      // ── Bottom nav ──
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : Colors.white,
          border: Border(
              top: BorderSide(
                  color: isDark
                      ? const Color(0x12FFFFFF)
                      : const Color(0x12000000))),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            height: 64,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: List.generate(_screens.length, (i) {
              final isActive = i == _selectedIndex;
              return NavigationDestination(
                icon: Icon(_icons[i]),
                selectedIcon: Icon(_icons[i], color: cs.primary),
                label: _labels[i].toUpperCase(),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Top Bar ────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final int selectedIndex;
  final bool isDark;
  final VoidCallback onThemeToggle;
  final dynamic stats;

  const _TopBar({
    required this.selectedIndex,
    required this.isDark,
    required this.onThemeToggle,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B0F1A) : const Color(0xFFF5F7FB),
        border: Border(
            bottom: BorderSide(
                color: isDark
                    ? const Color(0x0DFFFFFF)
                    : const Color(0x0D000000))),
      ),
      child: Row(
        children: [
          // Logo
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              'ZORO',
              style: GoogleFonts.rajdhani(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ),
          const Spacer(),

          // XP badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2235) : const Color(0xFFE8E5FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isDark
                      ? const Color(0x20FFFFFF)
                      : const Color(0x20000000)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.primary.withOpacity(0.6),
                              blurRadius: 4)
                        ])),
                const SizedBox(width: 6),
                Text(
                  '${stats.totalXp} XP',
                  style: GoogleFonts.shareTechMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Theme toggle button
          GestureDetector(
            onTap: onThemeToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: 40,
              height: 24,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF1A2235) : const Color(0xFFE2E5EF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isDark
                        ? const Color(0x20FFFFFF)
                        : const Color(0x20000000)),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                alignment:
                    isDark ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.primary : AppColors.secondary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color:
                              (isDark ? AppColors.primary : AppColors.secondary)
                                  .withOpacity(0.5),
                          blurRadius: 6)
                    ],
                  ),
                  child: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      size: 10,
                      color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
