import 'package:flutter/material.dart';

import '../../../../core/theme/cosmic_theme.dart';

/// Status filter labels in display order.
const List<String> statusFilters = ['All', 'To Do', 'In Progress', 'Completed'];

/// Category filter labels in display order.
const List<String> categoryFilters = [
  'All',
  'Work',
  'Personal',
  'Health',
  'Leisure',
  'Ideas',
];

/// Combined status (segmented) and category (chip wrap) filter controls.
class FilterBar extends StatelessWidget {
  /// Creates the filter bar.
  const FilterBar({
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedCategory,
    required this.onCategorySelected,
    super.key,
  });

  /// Currently selected status label.
  final String selectedStatus;

  /// Called when the user taps a status pill.
  final ValueChanged<String> onStatusSelected;

  /// Currently selected category label.
  final String selectedCategory;

  /// Called when the user taps a category chip.
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final status in statusFilters) ...[
              Expanded(
                child: _StatusPill(
                  label: status,
                  selected: selectedStatus == status,
                  onTap: () => onStatusSelected(status),
                ),
              ),
              if (status != statusFilters.last) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final category in categoryFilters)
              _CategoryChip(
                label: category,
                selected: selectedCategory == category,
                onTap: () => onCategorySelected(category),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? CosmicColors.tealPrimary : CosmicColors.darkSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? CosmicColors.tealPrimary
                : CosmicColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? CosmicColors.deepMidnight : CosmicColors.textMed,
          ),
        ),
      ),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? CosmicColors.violetSecondary
              : CosmicColors.darkSurface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? CosmicColors.violetSecondary
                : CosmicColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : CosmicColors.textMed,
          ),
        ),
      ),
    );
  }
}
