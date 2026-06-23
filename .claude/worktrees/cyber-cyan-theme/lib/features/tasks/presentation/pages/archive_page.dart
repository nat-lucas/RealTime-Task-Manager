import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/task.dart';
import '../controllers/task_controller.dart';

/// Lists archived tasks with restore and delete actions.
class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.find<TaskController>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navArchive)),
      body: SafeArea(
        child: Obx(() {
          final items = controller.archivedTasks;
          if (items.isEmpty) {
            return Center(
              child: Text(
                l10n.archiveEmpty,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) =>
                _ArchivedRow(task: items[index], controller: controller),
          );
        }),
      ),
    );
  }
}

class _ArchivedRow extends StatelessWidget {
  const _ArchivedRow({required this.task, required this.controller});

  final Task task;
  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(child: Text(task.title, style: theme.textTheme.bodyLarge)),
            TextButton(
              onPressed: () => controller.unarchive(task),
              child: Text(l10n.actionUnarchive),
            ),
            IconButton(
              tooltip: l10n.actionDelete,
              onPressed: () => controller.deleteWithUndo(task),
              icon: Icon(Icons.delete_outline, color: palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
