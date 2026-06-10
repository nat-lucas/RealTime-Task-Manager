import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/cosmic_theme.dart';
import '../../data/models/task.dart';

/// A single task row: completion toggle, metadata, status cycle, delete.
class TaskCard extends StatelessWidget {
  /// Creates a card for [task].
  const TaskCard({
    required this.task,
    required this.onToggleComplete,
    required this.onCycleStatus,
    required this.onDelete,
    super.key,
  });

  /// The task to render.
  final Task task;

  /// Toggles between `Done` and `Todo` via the round checkbox.
  final VoidCallback onToggleComplete;

  /// Cycles `Todo` -> `InProgress` -> `Done` via the status chip.
  final VoidCallback onCycleStatus;

  /// Soft-deletes the task.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status == 'Done';
    final hasFooter = task.dueDateMillis != null || task.status != 'Todo';

    return Container(
      key: Key('task_item_card_${task.id}'),
      decoration: BoxDecoration(
        color: isDone
            ? CosmicColors.darkSurface.withValues(alpha: 0.5)
            : CosmicColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? CosmicColors.cardBorder.withValues(alpha: 0.4)
              : CosmicColors.cardBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CompletionButton(isDone: isDone, onTap: onToggleComplete),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MetaRow(task: task),
                  const SizedBox(height: 4),
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDone
                          ? CosmicColors.textMed
                          : CosmicColors.textHigh,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      task.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: CosmicColors.textMed.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                  if (hasFooter) ...[
                    const SizedBox(height: 8),
                    _FooterRow(task: task, onCycleStatus: onCycleStatus),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: onDelete,
              iconSize: 18,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.delete,
                color: CosmicColors.critCrimson.withValues(alpha: 0.7),
              ),
              tooltip: 'Delete task',
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionButton extends StatelessWidget {
  const _CompletionButton({required this.isDone, required this.onTap});

  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        iconSize: 24,
        tooltip: 'Toggle completion',
        icon: Icon(
          isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isDone ? CosmicColors.tealPrimary : CosmicColors.textMed,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: CosmicColors.deepMidnight,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            task.category.toUpperCase(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: categoryColor(task.category),
            ),
          ),
        ),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: priorityColor(task.priority),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${task.priority} Prio',
              style: const TextStyle(
                fontSize: 10,
                color: CosmicColors.textMed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FooterRow extends StatelessWidget {
  const _FooterRow({required this.task, required this.onCycleStatus});

  final Task task;
  final VoidCallback onCycleStatus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (task.dueDateMillis case final millis?) ...[
          Icon(Icons.info, size: 11, color: CosmicColors.highlightAmber),
          const SizedBox(width: 3),
          Text(
            'Due ${DateFormat('MMM d, yyyy').format(DateTime.fromMillisecondsSinceEpoch(millis))}',
            style: const TextStyle(
              fontSize: 10,
              color: CosmicColors.highlightAmber,
            ),
          ),
          const SizedBox(width: 10),
        ],
        GestureDetector(
          onTap: onCycleStatus,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: statusBgColor(task.status),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _statusLabel(task.status),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: statusTextColor(task.status),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _statusLabel(String status) => switch (status) {
    'Todo' => 'TODO ➔',
    'InProgress' => 'IN PROGRESS ➔',
    'Done' => 'DONE ✓',
    _ => status,
  };
}
