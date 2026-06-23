import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/enums.dart';
import 'task_labels.dart';

/// A quiet, tappable chip showing a task's [status].
///
/// Tapping cycles the status via [onTap]. Styling stays neutral; the label
/// text (not color alone) communicates the state.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    required this.onTap,
    this.valueKey,
  });

  /// The status to render.
  final TaskStatus status;

  /// Called when the chip is tapped to cycle the status.
  final VoidCallback onTap;

  /// Optional stable key applied to the tappable surface for tests.
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final label = localizedStatus(l10n, status);
    return Semantics(
      button: true,
      label: '${l10n.a11yCycleStatus}: $label',
      child: Material(
        key: valueKey,
        color: palette.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          side: BorderSide(color: palette.hairline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
