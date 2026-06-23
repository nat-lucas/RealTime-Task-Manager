import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';

/// A round, accent-filled completion checkbox.
///
/// When [isDone] the circle fills with the accent and shows a check; otherwise
/// it renders as a hairline ring. [onTap] toggles completion.
class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    super.key,
    required this.isDone,
    required this.onTap,
    required this.semanticLabel,
    this.controlKey,
  });

  /// Whether the associated task is complete.
  final bool isDone;

  /// Toggles completion.
  final VoidCallback onTap;

  /// Accessible label describing the action.
  final String semanticLabel;

  /// Optional stable key for tests.
  final Key? controlKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      checked: isDone,
      label: semanticLabel,
      button: true,
      child: InkResponse(
        key: controlKey,
        onTap: onTap,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: AppCurves.standard,
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? palette.accent : Colors.transparent,
              border: Border.all(
                color: isDone ? palette.accent : palette.textTertiary,
                width: 1.5,
              ),
            ),
            child: isDone
                ? Icon(Icons.check, size: 14, color: palette.onAccent)
                : null,
          ),
        ),
      ),
    );
  }
}
