import 'package:flutter/material.dart';

class NordicColors {
  NordicColors._();

  static const Color canvas = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color cobalt = Color(0xFF2563EB);
  static const Color cobaltDark = Color(0xFF1D4ED8);
  static const Color indigoTint = Color(0xFFEFF6FF);
  static const Color indigoBorder = Color(0xFFBFDBFE);
  static const Color ink = Color(0xFF0F172A);
  static const Color inkSecondary = Color(0xFF475569);
  static const Color inkMuted = Color(0xFF64748B);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerTint = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFB45309);
  static const Color warningTint = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFDE68A);
}

class NordicTheme {
  NordicTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: NordicColors.cobalt,
      onPrimary: Colors.white,
      secondary: NordicColors.cobaltDark,
      onSecondary: Colors.white,
      error: NordicColors.danger,
      onError: Colors.white,
      surface: NordicColors.surface,
      onSurface: NordicColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: NordicColors.canvas,
      dividerColor: NordicColors.border,
      cardTheme: CardThemeData(
        color: NordicColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NordicColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NordicColors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NordicColors.border),
        ),
        titleTextStyle: const TextStyle(
          color: NordicColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: NordicColors.inkSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: NordicColors.ink,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleMedium: TextStyle(
          color: NordicColors.ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        bodyMedium: TextStyle(
          color: NordicColors.ink,
          fontSize: 14,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: NordicColors.inkMuted,
          fontSize: 13,
          height: 1.4,
        ),
      ),
    );
  }
}
