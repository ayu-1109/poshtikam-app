import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PoshtikamColors {
  static const royalPlum = Color(0xFF531954);
  static const royalPlumDark = Color(0xFF3A103B);
  static const warmGold = Color(0xFFC49A45);
  static const warmGoldLight = Color(0xFFF6EFE0);
  static const background = Color(0xFFFFFFFF);
  static const cardSurface = Color(0xFFF4F3F5);
  static const ink = Color(0xFF1D1720);
  static const muted = Color(0xFF6B6270);
  static const border = Color(0xFFE7E2EA);
}

class PoshtikamTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: PoshtikamColors.royalPlum,
        primary: PoshtikamColors.royalPlum,
        secondary: PoshtikamColors.warmGold,
        surface: PoshtikamColors.background,
        onSurface: PoshtikamColors.ink,
      ),
      scaffoldBackgroundColor: PoshtikamColors.background,
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: PoshtikamColors.ink,
        displayColor: PoshtikamColors.ink,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: PoshtikamColors.background,
        foregroundColor: PoshtikamColors.royalPlum,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: PoshtikamColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: PoshtikamColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PoshtikamColors.royalPlum,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
    );
  }
}
