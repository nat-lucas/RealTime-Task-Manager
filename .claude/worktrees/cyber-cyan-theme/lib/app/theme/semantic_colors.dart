import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Convenience access to the brightness-appropriate [AppColors] palette.
///
/// The theme is built from [AppColors] but only some values map onto
/// [ColorScheme]. This extension exposes the full semantic palette (success,
/// warning, danger, and the text tiers) so widgets can stay token-driven
/// without hardcoding hex values.
extension SemanticColors on BuildContext {
  /// The semantic palette matching the current brightness.
  AppColors get palette => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark()
      : AppColors.light();
}
