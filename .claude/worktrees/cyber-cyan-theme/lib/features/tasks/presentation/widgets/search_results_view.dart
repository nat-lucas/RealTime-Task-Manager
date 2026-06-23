import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/task.dart';
import '../controllers/task_controller.dart';
import 'add_edit_task_sheet.dart';
import 'task_card.dart';

/// A non-reorderable list showing the controller's current search results.
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({super.key, required this.controller});

  /// The task controller providing [TaskController.searchResults].
  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = controller.searchResults;
    if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text(
          l10n.searchEmpty,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.palette.textSecondary,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final task = results[index];
        return TaskCard(
          task: task,
          onToggleComplete: () => controller.toggleComplete(task),
          onCycleStatus: () => controller.cycleStatus(task),
          onToggleSubtask: (id) => controller.toggleSubtask(task, id),
          onAddSubtask: (title) => controller.addSubtask(task, title),
          onAction: (action) => _handleAction(context, task, action),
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
