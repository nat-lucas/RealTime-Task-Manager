import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/cosmic_theme.dart';

typedef AddTaskResult = ({
  String title,
  String description,
  String category,
  String priority,
});

const List<String> _categories = [
  'Work',
  'Personal',
  'Health',
  'Leisure',
  'Ideas',
];
const List<String> _priorities = ['Low', 'Medium', 'High'];

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({required this.onSave, super.key});
  final ValueChanged<AddTaskResult> onSave;

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  String _category = 'Work';
  String _priority = 'Medium';

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    if (_title.text.trim().isEmpty) {
      Get.snackbar(
        'Missing title',
        'Please write a title',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: CosmicColors.darkSurface,
        colorText: CosmicColors.textHigh,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    widget.onSave((
      title: _title.text,
      description: _desc.text,
      category: _category,
      priority: _priority,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: CosmicColors.darkSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: CosmicColors.cardBorder),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '✧ Create New Task',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: CosmicColors.tealPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _field(
                key: const Key('task_title_input'),
                controller: _title,
                label: 'Task Title',
                maxLines: 1,
              ),
              const SizedBox(height: 12),
              _field(
                key: const Key('task_desc_input'),
                controller: _desc,
                label: 'Short Description / URL',
                maxLines: 3,
              ),
              const SizedBox(height: 14),
              const _SectionLabel('Category'),
              const SizedBox(height: 6),
              _CategorySelector(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
              const SizedBox(height: 14),
              const _SectionLabel('Priority Level'),
              const SizedBox(height: 6),
              _PrioritySelector(
                selected: _priority,
                onSelected: (p) => setState(() => _priority = p),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: CosmicColors.textMed,
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    key: const Key('submit_button'),
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CosmicColors.tealPrimary,
                      foregroundColor: CosmicColors.deepMidnight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Orbit Plan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required int maxLines,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      key: key,
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: CosmicColors.textHigh),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: CosmicColors.textMed),
        filled: true,
        fillColor: CosmicColors.deepMidnight,
        border: border(CosmicColors.cardBorder),
        enabledBorder: border(CosmicColors.cardBorder),
        focusedBorder: border(CosmicColors.tealPrimary),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: CosmicColors.textMed,
      ),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final cat in _categories) ...[
          Expanded(
            child: _SelectablePill(
              label: cat,
              selected: selected == cat,
              selectedColor: CosmicColors.violetSecondary,
              selectedTextColor: Colors.white,
              fontSize: 10,
              verticalPadding: 8,
              onTap: () => onSelected(cat),
            ),
          ),
          if (cat != _categories.last) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final prio in _priorities) ...[
          Expanded(
            child: _SelectablePill(
              label: prio,
              selected: selected == prio,
              selectedColor: priorityColor(prio),
              selectedTextColor: CosmicColors.deepMidnight,
              fontSize: 11,
              verticalPadding: 10,
              bold: true,
              onTap: () => onSelected(prio),
            ),
          ),
          if (prio != _priorities.last) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.selectedTextColor,
    required this.fontSize,
    required this.verticalPadding,
    required this.onTap,
    this.bold = false,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final Color selectedTextColor;
  final double fontSize;
  final double verticalPadding;
  final bool bold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        decoration: BoxDecoration(
          color: selected ? selectedColor : CosmicColors.deepMidnight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? selectedColor : CosmicColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w900 : FontWeight.bold,
            color: selected ? selectedTextColor : CosmicColors.textMed,
          ),
        ),
      ),
    );
  }
}
