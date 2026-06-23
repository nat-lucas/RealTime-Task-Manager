import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/task_controller.dart';
import 'task_labels.dart';

/// Status segmented control plus a row of category chips.
///
/// Reads and drives the [TaskController]'s status and category filters.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.controller});

  /// The task controller whose filters are bound.
  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('filter_bar'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => SegmentedButton<StatusFilter>(
            segments: [
              ButtonSegment(
                value: StatusFilter.all,
                label: Text(l10n.filterAll),
              ),
              ButtonSegment(
                value: StatusFilter.todo,
                label: Text(l10n.filterTodo),
              ),
              ButtonSegment(
                value: StatusFilter.inProgress,
                label: Text(l10n.filterInProgress),
              ),
              ButtonSegment(
                value: StatusFilter.done,
                label: Text(l10n.filterDone),
              ),
            ],
            selected: {controller.statusFilter.value},
            showSelectedIcon: false,
            onSelectionChanged: (set) => controller.setStatusFilter(set.first),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 36,
          child: Obx(
            () => ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryChip(
                  label: l10n.filterAll,
                  selected: controller.categoryFilter.value == 'All',
                  onTap: () => controller.setCategoryFilter('All'),
                ),
                for (final category in kTaskCategories)
                  _CategoryChip(
                    label: localizedCategory(l10n, category),
                    selected: controller.categoryFilter.value == category,
                    onTap: () => controller.setCategoryFilter(category),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Material(
        color: selected
            ? palette.accent.withValues(alpha: 0.12)
            : palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          side: BorderSide(color: selected ? palette.accent : palette.hairline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected ? palette.accent : palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
