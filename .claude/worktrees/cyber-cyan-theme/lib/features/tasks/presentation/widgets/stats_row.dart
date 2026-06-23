import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/task_controller.dart';

/// A restrained progress summary: a thin bar plus done/total and breakdown.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.controller});

  /// The task controller providing the counts.
  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    return Obx(() {
      // Touch the reactive list so derived getters recompute on change.
      controller.tasks.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.control),
            child: LinearProgressIndicator(
              value: controller.completionRatio,
              minHeight: 4,
              backgroundColor: palette.hairline,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(
                l10n.statsDoneOfTotal(
                  controller.doneCount,
                  controller.totalCount,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  '${l10n.statsToDo(controller.todoCount)}  ·  '
                  '${l10n.statsInProgress(controller.inProgressCount)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}
