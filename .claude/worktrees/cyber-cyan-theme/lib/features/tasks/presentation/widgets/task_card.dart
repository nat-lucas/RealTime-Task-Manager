import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../rooms/presentation/controllers/room_controller.dart';
import '../../data/models/enums.dart';
import '../../data/models/task.dart';
import '../../domain/subtask_progress.dart' as progress;
import 'priority_indicator.dart';
import 'status_chip.dart';
import 'subtask_section.dart';
import 'task_checkbox.dart';
import 'task_labels.dart';

/// Action emitted from a task card's overflow menu.
enum TaskCardAction { edit, archive, delete }

/// A single task row: checkbox, title, meta, status chip, tags, and subtasks.
///
/// All mutations are delegated to callbacks so the card stays presentational.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onCycleStatus,
    required this.onAction,
    required this.onToggleSubtask,
    required this.onAddSubtask,
  });

  /// The task to render.
  final Task task;

  /// Toggles the task's completion.
  final VoidCallback onToggleComplete;

  /// Cycles the task's status.
  final VoidCallback onCycleStatus;

  /// Handles an overflow-menu [TaskCardAction].
  final void Function(TaskCardAction action) onAction;

  /// Toggles a subtask by id.
  final void Function(String subtaskId) onToggleSubtask;

  /// Adds a subtask with the given title.
  final void Function(String title) onAddSubtask;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final task = widget.task;
    final isDone = task.status == TaskStatus.done;
    final hasSubtasks = task.subtasks.isNotEmpty;

    return Card(
      key: ValueKey('task_card_${task.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TaskCheckbox(
                  controlKey: ValueKey('task_checkbox_${task.id}'),
                  isDone: isDone,
                  onTap: widget.onToggleComplete,
                  semanticLabel: l10n.a11yToggleComplete,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: isDone
                              ? palette.textSecondary
                              : palette.textPrimary,
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _MetaLine(task: task),
                    ],
                  ),
                ),
                _RoomAvatar(task: task),
                _OverflowMenu(onAction: widget.onAction),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xxl),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(
                    valueKey: ValueKey('task_status_${task.id}'),
                    status: task.status,
                    onTap: widget.onCycleStatus,
                  ),
                  PriorityIndicator(priority: task.priority),
                  for (final tag in task.tags) _TagChip(tag: tag),
                  if (hasSubtasks)
                    _DisclosureButton(
                      expanded: _expanded,
                      onTap: () => setState(() => _expanded = !_expanded),
                    ),
                ],
              ),
            ),
            if (hasSubtasks && _expanded)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xxl),
                child: SubtaskSection(
                  task: task,
                  onToggle: widget.onToggleSubtask,
                  onAdd: widget.onAddSubtask,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final locale = Localizations.localeOf(context).toString();
    final parts = <String>[localizedCategory(l10n, task.category)];
    if (task.dueDate != null) {
      parts.add(l10n.dueOn(DateFormat.yMMMd(locale).format(task.dueDate!)));
    }
    if (task.subtasks.isNotEmpty) {
      parts.add(
        l10n.subtaskProgress(
          progress.doneCount(task.subtasks),
          progress.totalCount(task.subtasks),
        ),
      );
    }
    return Text(
      parts.join('  ·  '),
      style: theme.textTheme.labelMedium?.copyWith(
        color: palette.textSecondary,
      ),
    );
  }
}

class _RoomAvatar extends StatelessWidget {
  const _RoomAvatar({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final room = Get.find<RoomController>();
    final palette = context.palette;
    return Obx(() {
      final active = room.activeRoom.value != null;
      final assignee = task.assignedTo;
      if (!active || assignee == null || assignee.isEmpty) {
        return const SizedBox.shrink();
      }
      final initials = assignee.substring(0, 1).toUpperCase();
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.xs),
        child: CircleAvatar(
          radius: 11,
          backgroundColor: palette.background,
          child: Text(
            initials,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: palette.textSecondary),
          ),
        ),
      );
    });
  }
}

class _OverflowMenu extends StatelessWidget {
  const _OverflowMenu({required this.onAction});

  final void Function(TaskCardAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<TaskCardAction>(
      icon: const Icon(Icons.more_horiz),
      tooltip: l10n.a11yTaskActions,
      onSelected: onAction,
      itemBuilder: (context) => [
        PopupMenuItem(value: TaskCardAction.edit, child: Text(l10n.actionEdit)),
        PopupMenuItem(
          value: TaskCardAction.archive,
          child: Text(l10n.actionArchive),
        ),
        PopupMenuItem(
          value: TaskCardAction.delete,
          child: Text(l10n.actionDelete),
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border.all(color: palette.hairline),
      ),
      child: Text(
        '#$tag',
        style: theme.textTheme.labelMedium?.copyWith(
          color: palette.textTertiary,
        ),
      ),
    );
  }
}

class _DisclosureButton extends StatelessWidget {
  const _DisclosureButton({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Semantics(
      button: true,
      expanded: expanded,
      label: l10n.a11yExpandSubtasks,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.control),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Icon(
            expanded ? Icons.expand_less : Icons.expand_more,
            size: 20,
            color: palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
