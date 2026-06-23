import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/enums.dart';
import '../../data/models/recurrence.dart';
import '../../data/models/subtask.dart';
import '../../data/models/task.dart';
import '../controllers/task_controller.dart';
import 'task_labels.dart';

/// A bottom sheet for creating or editing a task.
///
/// Pass an existing [task] to edit it; omit it to create a new one. Submitting
/// calls the appropriate [TaskController] method.
class AddEditTaskSheet extends StatefulWidget {
  const AddEditTaskSheet({super.key, this.task});

  /// The task to edit, or `null` to create a new one.
  final Task? task;

  /// Opens the sheet via Get's bottom sheet.
  static Future<void> show(BuildContext context, {Task? task}) {
    return Get.bottomSheet<void>(
      AddEditTaskSheet(task: task),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _categoryFree;
  late final TextEditingController _tagInput;
  late final TextEditingController _intervalInput;

  late String _category;
  late Priority _priority;
  late RecurrenceType _recurrenceType;
  late int _interval;
  late List<String> _tags;
  late List<Subtask> _subtasks;
  DateTime? _dueDate;
  DateTime? _reminderAt;

  Task? get _editing => widget.task;

  @override
  void initState() {
    super.initState();
    final t = _editing;
    _title = TextEditingController(text: t?.title ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _categoryFree = TextEditingController();
    _tagInput = TextEditingController();
    _category = t?.category ?? 'Work';
    _priority = t?.priority ?? Priority.medium;
    _recurrenceType = t?.recurrence.type ?? RecurrenceType.none;
    _interval = t?.recurrence.interval ?? 1;
    _intervalInput = TextEditingController(text: '$_interval');
    _tags = List<String>.from(t?.tags ?? const []);
    _subtasks = List<Subtask>.from(t?.subtasks ?? const []);
    _dueDate = t?.dueDate;
    _reminderAt = t?.reminderAt;
    if (!kTaskCategories.contains(_category)) {
      _categoryFree.text = _category;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _categoryFree.dispose();
    _tagInput.dispose();
    _intervalInput.dispose();
    super.dispose();
  }

  void _addTag() {
    final value = _tagInput.text.trim();
    if (value.isEmpty || _tags.contains(value)) return;
    setState(() {
      _tags = [..._tags, value];
      _tagInput.clear();
    });
  }

  void _addSubtask(String title) {
    final value = title.trim();
    if (value.isEmpty) return;
    setState(() {
      _subtasks = [
        ..._subtasks,
        Subtask(
          id: 'tmp_${DateTime.now().microsecondsSinceEpoch}',
          title: value,
        ),
      ];
    });
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderAt ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_reminderAt ?? now),
    );
    if (time == null) return;
    setState(() {
      _reminderAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = Get.find<TaskController>();
    final category = _categoryFree.text.trim().isNotEmpty
        ? _categoryFree.text.trim()
        : _category;
    final recurrence = Recurrence(
      type: _recurrenceType,
      interval: _recurrenceType == RecurrenceType.custom ? _interval : 1,
    );
    final editing = _editing;
    if (editing != null) {
      controller.updateTask(
        editing.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: category,
          tags: _tags,
          priority: _priority,
          dueDate: _dueDate,
          reminderAt: _reminderAt,
          recurrence: recurrence,
          subtasks: _subtasks,
        ),
      );
    } else {
      controller.createTask(
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: category,
        tags: _tags,
        priority: _priority,
        dueDate: _dueDate,
        reminderAt: _reminderAt,
        recurrence: recurrence,
        subtasks: _subtasks,
      );
    }
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Get.back<void>(),
      },
      child: Focus(
        autofocus: true,
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg + viewInsets,
              ),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _editing == null
                            ? l10n.sheetNewTask
                            : l10n.sheetEditTask,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _title,
                        autofocus: _editing == null,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(labelText: l10n.fieldTitle),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? l10n.titleRequired
                            : null,
                        onFieldSubmitted: (_) => _save(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _description,
                        minLines: 2,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: l10n.fieldDescription,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _CategoryField(
                        selected: _category,
                        freeText: _categoryFree,
                        onSelected: (value) =>
                            setState(() => _category = value),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _PriorityField(
                        priority: _priority,
                        onChanged: (value) => setState(() => _priority = value),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _DateField(
                        label: l10n.fieldDueDate,
                        value: _dueDate == null
                            ? null
                            : DateFormat.yMMMd(
                                Localizations.localeOf(context).toString(),
                              ).format(_dueDate!),
                        onPick: _pickDue,
                        onClear: () => setState(() => _dueDate = null),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DateField(
                        label: l10n.fieldReminder,
                        value: _reminderAt == null
                            ? null
                            : DateFormat.yMMMd(
                                Localizations.localeOf(context).toString(),
                              ).add_jm().format(_reminderAt!),
                        onPick: _pickReminder,
                        onClear: () => setState(() => _reminderAt = null),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _RecurrenceField(
                        type: _recurrenceType,
                        intervalController: _intervalInput,
                        onTypeChanged: (value) =>
                            setState(() => _recurrenceType = value),
                        onIntervalChanged: (value) =>
                            _interval = int.tryParse(value) ?? 1,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _TagsField(
                        tags: _tags,
                        controller: _tagInput,
                        onAdd: _addTag,
                        onRemove: (tag) => setState(
                          () => _tags = _tags.where((t) => t != tag).toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SubtasksField(
                        subtasks: _subtasks,
                        onAdd: _addSubtask,
                        onRemove: (id) => setState(
                          () => _subtasks = _subtasks
                              .where((s) => s.id != id)
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Get.back<void>(),
                              child: Text(l10n.actionCancel),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              onPressed: _save,
                              child: Text(l10n.actionSave),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: context.palette.textSecondary),
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.selected,
    required this.freeText,
    required this.onSelected,
  });

  final String selected;
  final TextEditingController freeText;
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.fieldCategory),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final category in kTaskCategories)
              ChoiceChip(
                label: Text(localizedCategory(l10n, category)),
                selected: selected == category && freeText.text.trim().isEmpty,
                onSelected: (_) => onSelected(category),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: freeText,
          decoration: InputDecoration(hintText: l10n.categoryAddHint),
        ),
      ],
    );
  }
}

class _PriorityField extends StatelessWidget {
  const _PriorityField({required this.priority, required this.onChanged});

  final Priority priority;
  final void Function(Priority) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.fieldPriority),
        SegmentedButton<Priority>(
          segments: [
            ButtonSegment(value: Priority.low, label: Text(l10n.priorityLow)),
            ButtonSegment(
              value: Priority.medium,
              label: Text(l10n.priorityMedium),
            ),
            ButtonSegment(value: Priority.high, label: Text(l10n.priorityHigh)),
          ],
          selected: {priority},
          showSelectedIcon: false,
          onSelectionChanged: (set) => onChanged(set.first),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final String? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.event, size: 18),
            label: Align(
              alignment: Alignment.centerLeft,
              child: Text(value ?? '$label — ${l10n.pickDate}'),
            ),
          ),
        ),
        if (value != null)
          IconButton(
            tooltip: l10n.clear,
            onPressed: onClear,
            icon: Icon(Icons.close, size: 18, color: palette.textSecondary),
          ),
      ],
    );
  }
}

class _RecurrenceField extends StatelessWidget {
  const _RecurrenceField({
    required this.type,
    required this.intervalController,
    required this.onTypeChanged,
    required this.onIntervalChanged,
  });

  final RecurrenceType type;
  final TextEditingController intervalController;
  final void Function(RecurrenceType) onTypeChanged;
  final void Function(String) onIntervalChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.fieldRecurrence),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _option(l10n.recurrenceNone, RecurrenceType.none),
            _option(l10n.recurrenceDaily, RecurrenceType.daily),
            _option(l10n.recurrenceWeekly, RecurrenceType.weekly),
            _option(l10n.recurrenceMonthly, RecurrenceType.monthly),
            _option(l10n.recurrenceEveryNDays, RecurrenceType.custom),
          ],
        ),
        if (type == RecurrenceType.custom) ...[
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: intervalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.recurrenceIntervalLabel,
            ),
            onChanged: onIntervalChanged,
          ),
        ],
      ],
    );
  }

  Widget _option(String label, RecurrenceType value) => ChoiceChip(
    label: Text(label),
    selected: type == value,
    onSelected: (_) => onTypeChanged(value),
  );
}

class _TagsField extends StatelessWidget {
  const _TagsField({
    required this.tags,
    required this.controller,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> tags;
  final TextEditingController controller;
  final VoidCallback onAdd;
  final void Function(String) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.fieldTags),
        if (tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tag in tags)
                  InputChip(
                    label: Text('#$tag'),
                    onDeleted: () => onRemove(tag),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onSubmitted: (_) => onAdd(),
                decoration: InputDecoration(hintText: l10n.tagAddHint),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.outlined(onPressed: onAdd, icon: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}

class _SubtasksField extends StatefulWidget {
  const _SubtasksField({
    required this.subtasks,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Subtask> subtasks;
  final void Function(String) onAdd;
  final void Function(String) onRemove;

  @override
  State<_SubtasksField> createState() => _SubtasksFieldState();
}

class _SubtasksFieldState extends State<_SubtasksField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    if (_controller.text.trim().isEmpty) return;
    widget.onAdd(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.fieldSubtasks),
        for (final subtask in widget.subtasks)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                Icon(
                  Icons.drag_indicator,
                  size: 18,
                  color: palette.textTertiary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    subtask.title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => widget.onRemove(subtask.id),
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(hintText: l10n.subtaskAddHint),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.outlined(onPressed: _add, icon: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}
