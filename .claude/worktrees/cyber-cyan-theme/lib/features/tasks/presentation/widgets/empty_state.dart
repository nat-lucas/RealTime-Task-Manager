import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Empty placeholder shown when no tasks exist, with a tappable example.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.exampleTitle,
    required this.onAddExample,
  });

  /// The example task title suggested to the user.
  final String exampleTitle;

  /// Called when the user taps to add the example task.
  final VoidCallback onAddExample;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    return Center(
      key: const ValueKey('empty_state'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 40,
              color: palette.textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.emptyTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.emptyBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            _ExampleCard(title: exampleTitle, onAdd: onAddExample),
          ],
        ),
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.title, required this.onAdd});

  final String title;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: palette.hairline),
      ),
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(
                Icons.radio_button_unchecked,
                size: 20,
                color: palette.textTertiary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.emptyExampleCta(title),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                l10n.emptyAddExample,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: palette.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
