import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/activity_event.dart';

/// A sober, read-only list of recent room activity.
class ActivityFeed extends StatelessWidget {
  const ActivityFeed({super.key, required this.events});

  /// The activity entries, newest first.
  final List<ActivityEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          l10n.activityEmpty,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
        ),
      );
    }
    return Column(
      children: [for (final event in events) _ActivityRow(event: event)],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.event});

  final ActivityEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final actor = event.actorName.isEmpty ? '—' : event.actorName;
    final verb = _verb(l10n);
    final text = event.type == ActivityType.memberJoined
        ? '$actor $verb'
        : "$actor $verb '${event.taskTitle}'";
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: AppSpacing.sm),
          Text(
            _relativeTime(l10n, event.createdAt),
            style: theme.textTheme.labelMedium?.copyWith(
              color: palette.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  String _verb(AppLocalizations l10n) => switch (event.type) {
    ActivityType.taskCreated => l10n.activityCreated,
    ActivityType.taskUpdated => l10n.activityUpdated,
    ActivityType.taskCompleted => l10n.activityCompleted,
    ActivityType.taskDeleted => l10n.activityDeleted,
    ActivityType.memberJoined => l10n.activityJoined,
  };

  String _relativeTime(AppLocalizations l10n, DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inHours < 1) return l10n.timeMinutes(diff.inMinutes);
    if (diff.inDays < 1) return l10n.timeHours(diff.inHours);
    return l10n.timeDays(diff.inDays);
  }
}
