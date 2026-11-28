import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'arcade_colors.dart';

/// App theme definition for Name Shooter.
/// Exclusively uses GoogleFonts.poppins for all typography across Light and Dark themes.
class ArcadeTheme {
  ArcadeTheme._();

  /// Dark Theme (Default Arcade Night)
  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme;
    final poppinsTheme = GoogleFonts.poppinsTextTheme(baseTextTheme).apply(
      bodyColor: ArcadeColors.darkTextPrimary,
      displayColor: ArcadeColors.darkTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ArcadeColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: ArcadeColors.neonCyan,
        onPrimary: ArcadeColors.darkBackground,
        secondary: ArcadeColors.neonMagenta,
        onSecondary: Colors.white,
        surface: ArcadeColors.darkSurface,
        onSurface: ArcadeColors.darkTextPrimary,
        error: ArcadeColors.neonRed,
        onError: Colors.white,
      ),
      textTheme: poppinsTheme,
      cardTheme: CardThemeData(
        color: ArcadeColors.darkCard,
        elevation: 8,
        shadowColor: ArcadeColors.neonCyan.withAlpha(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ArcadeColors.darkBorder, width: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArcadeColors.darkSurface,
        labelStyle: GoogleFonts.poppins(color: ArcadeColors.darkTextSecondary),
        hintStyle: GoogleFonts.poppins(
          color: ArcadeColors.darkTextSecondary.withAlpha(160),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.darkBorder,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.darkBorder,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.neonCyan,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ArcadeColors.neonRed, width: 1.5),
        ),
      ),
    );
  }

  /// Light Theme (Arcade Clean)
  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final poppinsTheme = GoogleFonts.poppinsTextTheme(baseTextTheme).apply(
      bodyColor: ArcadeColors.lightTextPrimary,
      displayColor: ArcadeColors.lightTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: ArcadeColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: ArcadeColors.neonCyanDark,
        onPrimary: Colors.white,
        secondary: ArcadeColors.neonMagenta,
        onSecondary: Colors.white,
        surface: ArcadeColors.lightSurface,
        onSurface: ArcadeColors.lightTextPrimary,
        error: ArcadeColors.neonRed,
        onError: Colors.white,
      ),
      textTheme: poppinsTheme,
      cardTheme: CardThemeData(
        color: ArcadeColors.lightCard,
        elevation: 4,
        shadowColor: Colors.black.withAlpha(25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ArcadeColors.lightBorder, width: 1.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArcadeColors.lightSurface,
        labelStyle: GoogleFonts.poppins(color: ArcadeColors.lightTextSecondary),
        hintStyle: GoogleFonts.poppins(
          color: ArcadeColors.lightTextSecondary.withAlpha(160),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.lightBorder,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.lightBorder,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ArcadeColors.neonCyanDark,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ArcadeColors.neonRed, width: 1.5),
        ),
      ),
    );
  }
}
