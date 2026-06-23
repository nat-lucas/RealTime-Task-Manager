import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// A search input bound to the task controller's query.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  /// Text controller backing the field.
  final TextEditingController controller;

  /// Focus node so the field can be focused via a shortcut.
  final FocusNode focusNode;

  /// Called as the query changes.
  final ValueChanged<String> onChanged;

  /// Called when the clear button is pressed.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: l10n.searchHint,
        prefixIcon: Icon(Icons.search, color: palette.textTertiary),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.searchClear,
                icon: const Icon(Icons.close, size: 18),
                onPressed: onClear,
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
    );
  }
}
