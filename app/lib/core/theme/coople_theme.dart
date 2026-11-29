import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens matching `coople-ui/UI_GUIDE.md`.
class CoopleColors {
  const CoopleColors._();

  static const bg = Color(0xFF170A26);
  static const surface = Color(0xFF24123A);
  static const surfaceLow = Color(0xFF1B0E2D);
  static const border = Color(0xFF3A2352);
  static const selectedBg = Color(0xFF2E1442);

  static const text = Color(0xFFFBEFE8);
  static const subtext = Color(0xFFD9CCE6);
  static const muted = Color(0xFFB8A6C9);
  static const mutedDim = Color(0xFF5B4478);

  static const pink = Color(0xFFF0508A);
  static const peach = Color(0xFFF7B58F);
  static const lavender = Color(0xFFB79CFF);
  static const green = Color(0xFF7EE0B0);
  static const greenBg = Color(0xFF1E3B33);
  static const danger = Color(0xFFFF6B6B);
  static const dangerBg = Color(0xFF3A1420);
  static const dangerText = Color(0xFFFFD6D6);

  // Vibe palette from UI_GUIDE.md
  static const vibeCoffee = Color(0xFFF7B58F);
  static const vibeWalk = Color(0xFF7EE0B0);
  static const vibeFootball = Color(0xFFB79CFF);
  static const vibeBrunch = Color(0xFFF0508A);
  static const vibeSunset = Color(0xFFFF9F6B);
  static const vibeGames = Color(0xFF8FD3FF);
  static const vibeDrive = Color(0xFFC6B5FF);
  static const vibeParty = Color(0xFFFFD166);
}

class CoopleTheme {
  const CoopleTheme._();

  static ThemeData dark() {
    final baseTextTheme = GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: CoopleColors.text,
      displayColor: CoopleColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CoopleColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: CoopleColors.pink,
        onPrimary: CoopleColors.bg,
        secondary: CoopleColors.peach,
        onSecondary: CoopleColors.bg,
        surface: CoopleColors.surface,
        onSurface: CoopleColors.text,
        error: CoopleColors.danger,
        onError: CoopleColors.dangerText,
        outline: CoopleColors.border,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.outfit(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 1.15,
          color: CoopleColors.text,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: CoopleColors.text,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: CoopleColors.text,
        ),
        titleMedium: GoogleFonts.outfit(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: CoopleColors.text,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: CoopleColors.text,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: CoopleColors.text,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: CoopleColors.muted,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: CoopleColors.muted,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CoopleColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CoopleColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CoopleColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CoopleColors.pink, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CoopleColors.danger),
        ),
        hintStyle: const TextStyle(color: CoopleColors.muted),
      ),
      dividerTheme: const DividerThemeData(
        color: CoopleColors.border,
        thickness: 1,
      ),
    );
  }
}
