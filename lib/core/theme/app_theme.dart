import 'package:flutter/material.dart';

class AppColors {
  // Primary — Stitch design uses vibrant lime green
  static const Color primary = Color(0xFF4ADE80);
  static const Color primaryDark = Color(0xFF3CE600);
  static const Color primaryLight = Color(0xFFDCFCE7);

  // Background — Stitch uses light lavender
  static const Color backgroundLight = Color(0xFFE3E1F7);
  static const Color backgroundDark = Color(0xFF1A1A2E);

  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF16213E);

  // Trophy cream background from rewards screen
  static const Color creamBg = Color(0xFFFDF8E1);

  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textPrimaryDark = Colors.white;

  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF374151);

  static const Color cardBorderLight = Color(0xFFE5E7EB);
  static const Color cardBorderDark = Color(0xFF374151);

  // Category colors
  static const Color categoryMemory = Color(0xFF8B5CF6);
  static const Color categoryReflexes = Color(0xFFEF4444);
  static const Color categoryAdventure = Color(0xFF3B82F6);
  static const Color categoryMath = Color(0xFFF59E0B);
  static const Color categoryArt = Color(0xFFEC4899);
  static const Color categoryReading = Color(0xFF14B8A6);
}

class AppTheme {
  static const String _fontFamily = 'Segoe UI';

  static TextTheme _textTheme(Brightness brightness) {
    final color = brightness == Brightness.light
        ? AppColors.textPrimaryLight
        : AppColors.textPrimaryDark;
    return TextTheme(
      displayLarge: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w900, fontSize: 32, color: color),
      displayMedium: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w800, fontSize: 28, color: color),
      displaySmall: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w700, fontSize: 24, color: color),
      headlineLarge: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w700, fontSize: 22, color: color),
      headlineMedium: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 20, color: color),
      headlineSmall: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 18, color: color),
      titleLarge: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 16, color: color),
      titleMedium: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w500, fontSize: 14, color: color),
      titleSmall: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w500, fontSize: 12, color: color),
      bodyLarge: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w400, fontSize: 16, color: color),
      bodyMedium: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w400, fontSize: 14, color: color),
      bodySmall: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w400, fontSize: 12, color: color),
      labelLarge: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600, fontSize: 14, color: color),
      labelMedium: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w500, fontSize: 12, color: color),
      labelSmall: TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w500, fontSize: 11, color: color),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
      textTheme: _textTheme(Brightness.light),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,
      textTheme: _textTheme(Brightness.dark),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
