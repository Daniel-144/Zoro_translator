// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Dark mode
  static const darkBg = Color(0xFF0B0F1A);
  static const darkSurface = Color(0xFF111827);
  static const darkCard = Color(0xFF1A2235);
  static const darkBorder = Color(0x12FFFFFF);

  // Light mode
  static const lightBg = Color(0xFFF5F7FB);
  static const lightSurface = Color(0xFFECEEF4);
  static const lightCard = Color(0xFFE2E5EF);
  static const lightBorder = Color(0x12000000);

  // Brand (shared)
  static const primary = Color(0xFF7C5CFF);
  static const primaryGlow = Color(0x557C5CFF);
  static const secondary = Color(0xFF00D4FF);
  static const secondaryGlow = Color(0x4400D4FF);
  static const accent = Color(0xFF22C55E);
  static const accentGlow = Color(0x4422C55E);
  static const danger = Color(0xFFEF4444);
  static const fire = Color(0xFFF87171);

  // Habit palette
  static const habitColors = [
    Color(0xFF7C5CFF),
    Color(0xFF00D4FF),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFFF87171),
    Color(0xFFA78BFA),
    Color(0xFF34D399),
  ];
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.darkSurface,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: const Color(0xFFE6EAF2),
      ),
      textTheme: _textTheme(const Color(0xFFE6EAF2)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.primary.withOpacity(0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.exo2(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 0.5,
            );
          }
          return GoogleFonts.exo2(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF5A6480),
            letterSpacing: 0.5,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary, size: 22);
          }
          return const IconThemeData(color: Color(0xFF5A6480), size: 22);
        }),
      ),
      cardTheme: CardTheme(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle:
            GoogleFonts.exo2(color: const Color(0xFF5A6480), fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF6D5DF6),
        secondary: const Color(0xFF0EA5E9),
        tertiary: const Color(0xFF16A34A),
        surface: AppColors.lightSurface,
        error: const Color(0xFFDC2626),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: const Color(0xFF1F2937),
      ),
      textTheme: _textTheme(const Color(0xFF1F2937)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: const Color(0xFF6D5DF6).withOpacity(0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.exo2(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF6D5DF6),
              letterSpacing: 0.5,
            );
          }
          return GoogleFonts.exo2(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF9CA3AF),
            letterSpacing: 0.5,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF6D5DF6), size: 22);
          }
          return const IconThemeData(color: Color(0xFF9CA3AF), size: 22);
        }),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF6D5DF6), width: 1.5),
        ),
        hintStyle:
            GoogleFonts.exo2(color: const Color(0xFF9CA3AF), fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static TextTheme _textTheme(Color base) {
    return TextTheme(
      displayLarge: GoogleFonts.rajdhani(
          fontSize: 32, fontWeight: FontWeight.w700, color: base),
      displayMedium: GoogleFonts.rajdhani(
          fontSize: 26, fontWeight: FontWeight.w700, color: base),
      displaySmall: GoogleFonts.rajdhani(
          fontSize: 22, fontWeight: FontWeight.w700, color: base),
      headlineLarge: GoogleFonts.rajdhani(
          fontSize: 20, fontWeight: FontWeight.w700, color: base),
      headlineMedium: GoogleFonts.exo2(
          fontSize: 18, fontWeight: FontWeight.w600, color: base),
      headlineSmall: GoogleFonts.exo2(
          fontSize: 16, fontWeight: FontWeight.w600, color: base),
      titleLarge: GoogleFonts.exo2(
          fontSize: 15, fontWeight: FontWeight.w600, color: base),
      titleMedium: GoogleFonts.exo2(
          fontSize: 14, fontWeight: FontWeight.w500, color: base),
      titleSmall: GoogleFonts.exo2(
          fontSize: 13, fontWeight: FontWeight.w500, color: base),
      bodyLarge: GoogleFonts.exo2(
          fontSize: 15, fontWeight: FontWeight.w400, color: base),
      bodyMedium: GoogleFonts.exo2(
          fontSize: 14, fontWeight: FontWeight.w400, color: base),
      bodySmall: GoogleFonts.exo2(
          fontSize: 12, fontWeight: FontWeight.w400, color: base),
      labelLarge: GoogleFonts.exo2(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: base),
      labelMedium: GoogleFonts.exo2(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: base),
      labelSmall: GoogleFonts.exo2(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: base),
    );
  }
}
