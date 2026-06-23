import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

/// Builds the calm, restrained light theme for Orbit Plan.
ThemeData buildLightTheme() => _buildTheme(AppColors.light());

/// Builds the calm, restrained dark theme for Orbit Plan.
ThemeData buildDarkTheme() => _buildTheme(AppColors.dark());

ThemeData _buildTheme(AppColors c) {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: c.accent,
        brightness: c.brightness,
      ).copyWith(
        primary: c.accent,
        onPrimary: c.onAccent,
        surface: c.surface,
        onSurface: c.textPrimary,
        error: c.danger,
        onError: c.onAccent,
        outline: c.hairline,
        outlineVariant: c.hairline,
      );

  final textTheme = _buildTextTheme(c);
  final isLight = c.brightness == Brightness.light;
  final controlRadius = BorderRadius.circular(AppRadii.control);

  return ThemeData(
    useMaterial3: true,
    brightness: c.brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: c.background,
    textTheme: textTheme,
    dividerColor: c.hairline,
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      // Soft shadow in light mode; dark mode leans on surface lightness only.
      shadowColor: isLight
          ? Colors.black.withValues(alpha: 0.04)
          : Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: c.hairline),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: c.textPrimary,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: c.textPrimary),
    ),
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isLight ? c.surface : c.surfaceRaised,
      labelStyle: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.textTertiary),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: c.hairline),
      ),
      border: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: c.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: c.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide(color: c.danger, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return _darken(c.accent, 0.06);
          }
          return c.accent;
        }),
        foregroundColor: WidgetStatePropertyAll(c.onAccent),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return _darken(c.accent, 0.06);
          }
          return c.accent;
        }),
        foregroundColor: WidgetStatePropertyAll(c.onAccent),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(c.accent),
        textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(c.accent),
        side: WidgetStatePropertyAll(BorderSide(color: c.hairline)),
        textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.accent.withValues(alpha: 0.12),
      checkmarkColor: c.accent,
      labelStyle: textTheme.labelMedium,
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: c.accent),
      side: BorderSide(color: c.hairline),
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      elevation: 2,
      focusElevation: 2,
      hoverElevation: 2,
      highlightElevation: 2,
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceRaised,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.textPrimary),
      actionTextColor: c.accent,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sheet),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.sheet),
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.textSecondary,
      textColor: c.textPrimary,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.labelMedium?.copyWith(
        color: c.textSecondary,
      ),
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.hairline,
      circularTrackColor: c.hairline,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}

/// Builds the Inter-based type scale, colored with the palette's primary text.
TextTheme _buildTextTheme(AppColors c) {
  final base = GoogleFonts.interTextTheme();
  return base
      .copyWith(
        titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        bodyLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.45,
        ),
        labelMedium: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
        labelSmall: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      )
      .apply(
        fontFamily: GoogleFonts.inter().fontFamily,
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      );
}

/// Returns [color] darkened by [amount] (0..1) in HSL lightness space.
Color _darken(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
  return hsl.withLightness(lightness).toColor();
}
