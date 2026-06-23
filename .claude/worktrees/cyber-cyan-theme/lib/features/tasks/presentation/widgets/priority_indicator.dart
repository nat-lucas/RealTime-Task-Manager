import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/enums.dart';
import 'task_labels.dart';

/// A small colored dot plus text label conveying a task's [priority].
///
/// Color is never the only signal: the text label is always present so the
/// indicator stays accessible to color-blind users and screen readers.
class PriorityIndicator extends StatelessWidget {
  const PriorityIndicator({super.key, required this.priority});

  /// The priority to display.
  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final dotColor = switch (priority) {
      Priority.high => palette.danger,
      Priority.medium => palette.warning,
      Priority.low => palette.textTertiary,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          localizedPriority(l10n, priority),
          style: theme.textTheme.labelMedium?.copyWith(
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}
