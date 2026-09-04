import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CoopleTheme {
  // Brand Palette
  static const Color bgDarkest = Color(0xFF07030C);
  static const Color bgPrimary = Color(0xFF0C0617);
  static const Color bgDark = bgPrimary;
  static const Color bgSecondary = Color(0xFF140B24);
  static const Color bgSurface = Color(0xFF1B0F30);
  static const Color bgCard = Color(0xCC1A0E2A);

  static const Color pink = Color(0xFFFF5A79);
  static const Color purple = Color(0xFFA855F7);
  static const Color peach = Color(0xFFFFB38A);
  static const Color violet = Color(0xFF7C3AED);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color rose = Color(0xFFF43F5E);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDim = Color(0xFF64748B);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pink, purple, peach],
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x33FF5A79), Color(0x33A855F7)],
  );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDarkest,
      primaryColor: pink,
      colorScheme: const ColorScheme.dark(
        primary: pink,
        secondary: purple,
        surface: bgSurface,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: textPrimary),
        displayMedium: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w700, color: textPrimary),
        titleLarge: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: textPrimary),
        titleMedium: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
        bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 15, color: textSecondary),
        bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted),
        labelSmall: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgDarkest.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary),
      ),
    );
  }
}
