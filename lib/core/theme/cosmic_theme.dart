import 'package:flutter/material.dart';

abstract final class CosmicColors {
  static const Color deepMidnight = Color(0xFF0F121F);
  static const Color darkSurface = Color(0xFF161A30);
  static const Color tealPrimary = Color(0xFF00FFCC);
  static const Color tealDark = Color(0xFF0B666A);
  static const Color violetSecondary = Color(0xFF8A2BE2);
  static const Color highlightAmber = Color(0xFFFFB000);
  static const Color critCrimson = Color(0xFFFF3B30);
  static const Color cardBorder = Color(0xFF2C324E);
  static const Color textHigh = Color(0xFFF3F5F9);
  static const Color textMed = Color(0xFFA0A5C0);
}


ThemeData buildCosmicTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: CosmicColors.tealPrimary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: CosmicColors.tealPrimary,
        secondary: CosmicColors.violetSecondary,
        surface: CosmicColors.darkSurface,
        error: CosmicColors.critCrimson,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: CosmicColors.deepMidnight,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: CosmicColors.textHigh, height: 1.4),
      bodyLarge: TextStyle(color: CosmicColors.textHigh, height: 1.5),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: CosmicColors.tealPrimary,
      foregroundColor: CosmicColors.deepMidnight,
    ),
  );
}


Color categoryColor(String category) => switch (category) {
  'Work' => CosmicColors.tealPrimary,
  'Personal' => const Color(0xFF90CAF9),
  'Health' => const Color(0xFFA5D6A7),
  'Leisure' => const Color(0xFFFFF59D),
  'Ideas' => const Color(0xFFEF9A9A),
  _ => CosmicColors.textMed,
};


Color priorityColor(String priority) => switch (priority) {
  'Low' => CosmicColors.textMed,
  'Medium' => const Color(0xFFD0BCFF),
  'High' => CosmicColors.highlightAmber,
  _ => CosmicColors.textMed,
};


Color statusBgColor(String status) => switch (status) {
  'Todo' => CosmicColors.highlightAmber.withValues(alpha: 0.15),
  'InProgress' => CosmicColors.violetSecondary.withValues(alpha: 0.25),
  'Done' => CosmicColors.tealPrimary.withValues(alpha: 0.15),
  _ => Colors.transparent,
};


Color statusTextColor(String status) => switch (status) {
  'Todo' => CosmicColors.highlightAmber,
  'InProgress' => const Color(0xFFD0BCFF),
  'Done' => CosmicColors.tealPrimary,
  _ => CosmicColors.textMed,
};
