import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours from the Coople screens (plum background, pink action, peach accent).
class C {
  static const bg = Color(0xFF170A26);
  static const surface = Color(0xFF24123A);
  static const surfaceLow = Color(0xFF1B0E2D);
  static const border = Color(0xFF3A2352);
  static const text = Color(0xFFFBEFE8);
  static const muted = Color(0xFFB8A6C9);
  static const pink = Color(0xFFF0508A);
  static const peach = Color(0xFFF7B58F);
  static const lavender = Color(0xFFB79CFF); // men
  static const green = Color(0xFF7EE0B0);
  static const danger = Color(0xFFFF6B6B);
}

ThemeData coopleTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final body = GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: C.text, displayColor: C.text);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.pink, onPrimary: C.bg, secondary: C.peach, surface: C.surface, onSurface: C.text, error: C.danger,
    ),
    textTheme: body.copyWith(
      headlineMedium: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w600, color: C.text),
      titleLarge: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: C.text),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: C.bg, elevation: 0, foregroundColor: C.text),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.pink, foregroundColor: C.bg, minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.text, side: const BorderSide(color: C.border), minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: C.surface, selectedColor: C.pink, side: const BorderSide(color: C.border),
      labelStyle: const TextStyle(color: C.text), secondaryLabelStyle: const TextStyle(color: C.bg),
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: C.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.border)),
      labelStyle: const TextStyle(color: C.muted),
    ),
    cardTheme: CardThemeData(
      color: C.surface, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: C.border)),
    ),
  );
}
