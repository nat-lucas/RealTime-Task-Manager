import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/models/task.dart';
import '../controllers/task_controller.dart';
import 'add_edit_task_sheet.dart';
import 'task_card.dart';

/// A reorderable list of task cards bound to [controller.filteredTasks].
///
/// Reordering is delegated to the controller; per-card actions resolve to the
/// matching controller mutation.
class TaskListView extends StatelessWidget {
  const TaskListView({super.key, required this.controller});

  /// The task controller driving the list.
  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final tasks = controller.filteredTasks;
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl * 2),
      itemCount: tasks.length,
      onReorderItem: (oldIndex, newIndex) {
        // onReorderItem reports the final index directly; the controller's
        // reorder() expects raw onReorder semantics (newIndex not yet adjusted
        // for the removed item), so re-add the offset it will subtract.
        controller.reorder(
          oldIndex,
          newIndex > oldIndex ? newIndex + 1 : newIndex,
        );
      },
      proxyDecorator: (child, index, animation) =>
          Material(color: Colors.transparent, child: child),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          key: ValueKey('task_reorder_${task.id}'),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: TaskCard(
            task: task,
            onToggleComplete: () => controller.toggleComplete(task),
            onCycleStatus: () => controller.cycleStatus(task),
            onToggleSubtask: (id) => controller.toggleSubtask(task, id),
            onAddSubtask: (title) => controller.addSubtask(task, title),
            onAction: (action) => _handleAction(context, task, action),
          ),
        );
      },
    );
  }

  void _handleAction(BuildContext context, Task task, TaskCardAction action) {
    switch (action) {
      case TaskCardAction.edit:
        AddEditTaskSheet.show(context, task: task);
      case TaskCardAction.archive:
        controller.archive(task);
      case TaskCardAction.delete:
        controller.deleteWithUndo(task);
    }
  }
}
