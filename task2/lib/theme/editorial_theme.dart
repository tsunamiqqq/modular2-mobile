import 'package:flutter/material.dart';

class EditorialColors {
  static const Color parchment = Color(0xFFFBF7F0);
  static const Color ivory = Color(0xFFFFFDF9);
  static const Color hairline = Color(0xFFE5DCCB);
  static const Color forest = Color(0xFF1B4332);
  static const Color forestSoft = Color(0xFFE9F2ED);
  static const Color terracotta = Color(0xFFC85A32);
  static const Color terracottaSoft = Color(0xFFFCEEE8);
  static const Color charcoal = Color(0xFF1F2933);
  static const Color mutedInk = Color(0xFF5A6570);
  static const Color warmSand = Color(0xFFF3ECE0);
}

ThemeData buildEditorialTheme() {
  final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: EditorialColors.forest,
    brightness: Brightness.light,
    primary: EditorialColors.forest,
    onPrimary: Colors.white,
    secondary: EditorialColors.terracotta,
    onSecondary: Colors.white,
    surface: EditorialColors.ivory,
    onSurface: EditorialColors.charcoal,
    error: EditorialColors.terracotta,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: EditorialColors.parchment,
    appBarTheme: const AppBarTheme(
      backgroundColor: EditorialColors.parchment,
      foregroundColor: EditorialColors.charcoal,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: EditorialColors.charcoal,
        fontSize: 21,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: EditorialColors.ivory,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EditorialColors.hairline),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: EditorialColors.ivory,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: EditorialColors.hairline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: EditorialColors.ivory,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: EditorialColors.mutedInk),
      labelStyle: const TextStyle(
        color: EditorialColors.forest,
        fontWeight: FontWeight.w600,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EditorialColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EditorialColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EditorialColors.forest, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EditorialColors.terracotta),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: EditorialColors.terracotta,
          width: 1.6,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EditorialColors.forest,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: EditorialColors.charcoal,
        side: const BorderSide(color: EditorialColors.hairline),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: EditorialColors.forest,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: EditorialColors.charcoal,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    dividerTheme: const DividerThemeData(
      color: EditorialColors.hairline,
      thickness: 1,
    ),
  );
}
