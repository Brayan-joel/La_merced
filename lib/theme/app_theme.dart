import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class AppColors {
  static const background = Color(0xFFF5F1E8);
  static const foreground = Color(0xFF3D2817);
  static const card = Color(0xFFFFFDF9);
  static const primary = Color(0xFF6B4423);
  static const olive = Color(0xFF7A9B6E);
  static const muted = Color(0xFFE8DCC8);
  static const secondary = Color(0xFF8B7355);
  static const border = Color(0x2B6B4423);
}

class AppTheme {
  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.olive,
      surface: AppColors.card,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.dmSansTextTheme().apply(
      bodyColor: AppColors.foreground,
      displayColor: AppColors.foreground,
    ).copyWith(
      headlineLarge: GoogleFonts.bitter(fontSize: 30, fontWeight: FontWeight.w700),
      headlineMedium: GoogleFonts.bitter(fontSize: 24, fontWeight: FontWeight.w700),
      titleLarge: GoogleFonts.bitter(fontSize: 20, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.olive, width: 2)),
    ),
  );
}
