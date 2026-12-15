import 'package:flutter/material.dart';

/// Korsan Hazinesi oyunu için denizci / hazine temalı renk paleti ve tema.
class PirateColors {
  PirateColors._();

  static const Color oceanDeep = Color(0xFF0A1520);
  static const Color oceanMid = Color(0xFF102234);
  static const Color cabinSurface = Color(0xFF162B40);
  static const Color cabinElevated = Color(0xFF1E3852);
  static const Color woodDark = Color(0xFF2B1D14);
  static const Color woodLight = Color(0xFF5C3A21);

  static const Color goldBright = Color(0xFFF6C445);
  static const Color goldWarm = Color(0xFFD99A26);
  static const Color brassMuted = Color(0xFF7D6333);
  static const Color parchment = Color(0xFFF3E7CE);

  static const Color emerald = Color(0xFF2EE59D);
  static const Color ruby = Color(0xFFFF6B6B);
  static const Color compassBlue = Color(0xFF38BDF8);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF9FB2C8);
  static const Color borderSubtle = Color(0xFF2A4763);
}

class PirateTheme {
  PirateTheme._();

  static ThemeData build() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: PirateColors.oceanDeep,
      colorScheme: const ColorScheme.dark(
        primary: PirateColors.goldBright,
        onPrimary: PirateColors.oceanDeep,
        secondary: PirateColors.emerald,
        onSecondary: PirateColors.oceanDeep,
        surface: PirateColors.cabinSurface,
        onSurface: PirateColors.textPrimary,
        error: PirateColors.ruby,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PirateColors.oceanDeep,
        foregroundColor: PirateColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: PirateColors.cabinSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: PirateColors.borderSubtle),
        ),
      ),
    );
  }
}
