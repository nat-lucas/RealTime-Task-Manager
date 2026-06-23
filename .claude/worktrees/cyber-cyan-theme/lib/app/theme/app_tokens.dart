/// Design tokens for Orbit Plan.
///
/// These are the single source of truth for spacing, radii, motion, and the
/// color palette. Type scale lives in [AppTheme] as a [TextTheme] so that
/// `MediaQuery` text scaling applies; do not hardcode font sizes in widgets.
library;

import 'package:flutter/material.dart';

/// Spacing scale in logical pixels.
///
/// Use these instead of raw numbers so rhythm stays consistent across the app.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radii for surfaces and controls.
abstract final class AppRadii {
  static const double card = 10;
  static const double control = 10;
  static const double sheet = 16;
}

/// Standard animation durations.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 180);
  static const Duration slow = Duration(milliseconds: 220);
}

/// Standard easing curves.
abstract final class AppCurves {
  static const Curve standard = Curves.easeOutCubic;
}

/// Semantic color palette for a single brightness.
///
/// Build instances with [AppColors.light] or [AppColors.dark]. The values here
/// drive [ThemeData] so the approved tokens win over any seed-derived defaults.
@immutable
class AppColors {
  const AppColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// The light palette.
  factory AppColors.light() => const AppColors(
    brightness: Brightness.light,
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1B1C1E),
    textSecondary: Color(0xFF6A6E76),
    textTertiary: Color(0xFF9CA0A8),
    hairline: Color(0xFFE7E8EC),
    accent: Color(0xFF3E63DD),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF3C9A6B),
    warning: Color(0xFFB5811F),
    danger: Color(0xFFC24A3E),
  );

  /// The dark palette.
  factory AppColors.dark() => const AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF16171A),
    surface: Color(0xFF1D1F23),
    surfaceRaised: Color(0xFF24262B),
    textPrimary: Color(0xFFECEDEF),
    textSecondary: Color(0xFF9CA0A8),
    textTertiary: Color(0xFF6E727A),
    hairline: Color(0xFF2A2D33),
    accent: Color(0xFF5B7CFA),
    onAccent: Color(0xFF0E0F12),
    success: Color(0xFF4FB07E),
    warning: Color(0xFFD2A24C),
    danger: Color(0xFFE06A5E),
  );

  /// The brightness this palette is designed for.
  final Brightness brightness;

  /// App background, behind all surfaces.
  final Color background;

  /// Default card/sheet surface.
  final Color surface;

  /// Slightly elevated surface used for raised controls in dark mode.
  final Color surfaceRaised;

  /// Primary text and icon color.
  final Color textPrimary;

  /// Secondary text such as labels and supporting copy.
  final Color textSecondary;

  /// Tertiary text such as hints and de-emphasized meta.
  final Color textTertiary;

  /// Thin divider and border color.
  final Color hairline;

  /// Primary accent used for interactive emphasis.
  final Color accent;

  /// Foreground color drawn on top of [accent].
  final Color onAccent;

  /// Positive/confirmation color.
  final Color success;

  /// Caution color.
  final Color warning;

  /// Destructive/error color.
  final Color danger;
}
