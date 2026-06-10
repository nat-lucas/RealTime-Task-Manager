import 'package:flutter/material.dart';

import '../../../../core/theme/cosmic_theme.dart';

/// Placeholder card shown when no tasks match the current view.
class EmptyState extends StatelessWidget {
  /// Creates the empty state.
  ///
  /// [hasTasksAtAll] distinguishes "no tasks exist" from "filters hide all".
  const EmptyState({
    required this.hasTasksAtAll,
    required this.selectedStatus,
    required this.selectedCategory,
    super.key,
  });

  /// Whether any active task exists regardless of filters.
  final bool hasTasksAtAll;

  /// The active status filter, surfaced in the filtered message.
  final String selectedStatus;

  /// The active category filter, surfaced in the filtered message.
  final String selectedCategory;

  @override
  Widget build(BuildContext context) {
    final title = hasTasksAtAll ? 'No Matching Tasks' : 'Celestial Silence';
    final subtitle = hasTasksAtAll
        ? 'No task matches the active filter constraints '
              '($selectedStatus / Category: $selectedCategory). '
              'Try resetting parameters.'
        : 'Your orbit planner is clean and free. Tap the floating button '
              '(+) or connect to a sync room to load collaborative checklists!';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: CosmicColors.darkSurface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: CosmicColors.cardBorder.withValues(alpha: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasTasksAtAll ? Icons.filter_list : Icons.list,
                size: 54,
                color: CosmicColors.tealDark,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: CosmicColors.textHigh,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: CosmicColors.textMed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
