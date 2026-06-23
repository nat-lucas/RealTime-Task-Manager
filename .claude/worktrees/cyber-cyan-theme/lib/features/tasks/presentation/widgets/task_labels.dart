import '../../../../l10n/app_localizations.dart';
import '../../data/models/enums.dart';

/// The fixed set of task categories offered in filters and the editor.
const List<String> kTaskCategories = <String>[
  'Work',
  'Personal',
  'Health',
  'Leisure',
  'Ideas',
];

/// Maps canonical (English) category keys to localized labels.
String localizedCategory(AppLocalizations l10n, String category) =>
    switch (category) {
      'Work' => l10n.categoryWork,
      'Personal' => l10n.categoryPersonal,
      'Health' => l10n.categoryHealth,
      'Leisure' => l10n.categoryLeisure,
      'Ideas' => l10n.categoryIdeas,
      _ => category,
    };

/// Localized label for a [Priority].
String localizedPriority(AppLocalizations l10n, Priority priority) =>
    switch (priority) {
      Priority.low => l10n.priorityLow,
      Priority.medium => l10n.priorityMedium,
      Priority.high => l10n.priorityHigh,
    };

/// Localized label for a [TaskStatus].
String localizedStatus(AppLocalizations l10n, TaskStatus status) =>
    switch (status) {
      TaskStatus.todo => l10n.statusTodo,
      TaskStatus.inProgress => l10n.statusInProgress,
      TaskStatus.done => l10n.statusDone,
    };
