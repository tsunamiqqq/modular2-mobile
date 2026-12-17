import 'package:flutter/material.dart';

class StudioColors {
  static const Color canvas = Color(0xFFFAF5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEAE0D5);
  static const Color primary = Color(0xFFEA580C);
  static const Color primarySoft = Color(0xFFFFF1E6);
  static const Color espresso = Color(0xFF1F1714);
  static const Color muted = Color(0xFF6E5B52);
  static const Color sage = Color(0xFF15803D);
  static const Color sageSoft = Color(0xFFDCFCE7);
  static const Color crimson = Color(0xFFDC2626);
  static const Color crimsonSoft = Color(0xFFFEE2E2);
  static const Color amberSoft = Color(0xFFFEF3C7);
}

ThemeData buildStudioTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: StudioColors.primary,
    brightness: Brightness.light,
    primary: StudioColors.primary,
    onPrimary: Colors.white,
    surface: StudioColors.surface,
    onSurface: StudioColors.espresso,
    error: StudioColors.crimson,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: StudioColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: StudioColors.canvas,
      foregroundColor: StudioColors.espresso,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: StudioColors.espresso,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: StudioColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: StudioColors.border, width: 1.2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: StudioColors.surface,
      hintStyle: const TextStyle(color: StudioColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: StudioColors.border, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: StudioColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: StudioColors.primary, width: 1.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: StudioColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: StudioColors.espresso,
        side: const BorderSide(color: StudioColors.border, width: 1.3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: StudioColors.surface,
      indicatorColor: StudioColors.primarySoft,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? StudioColors.primary : StudioColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? StudioColors.primary : StudioColors.muted,
        );
      }),
    ),
  );
}
