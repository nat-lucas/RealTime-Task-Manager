// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Orbit Plan';

  @override
  String get navHome => 'Home';

  @override
  String get navArchive => 'Archive';

  @override
  String get navSettings => 'Settings';

  @override
  String get syncLocalOnly => 'Local only';

  @override
  String get syncSynced => 'Synced';

  @override
  String syncSyncedRoom(String code) {
    return 'Synced · $code';
  }

  @override
  String statsDoneOfTotal(int done, int total) {
    return '$done of $total done';
  }

  @override
  String statsToDo(int count) {
    return '$count to do';
  }

  @override
  String statsInProgress(int count) {
    return '$count in progress';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterTodo => 'To Do';

  @override
  String get filterInProgress => 'In Progress';

  @override
  String get filterDone => 'Done';

  @override
  String get categoryWork => 'Work';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryLeisure => 'Leisure';

  @override
  String get categoryIdeas => 'Ideas';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get statusTodo => 'To do';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDone => 'Done';

  @override
  String get emptyTitle => 'No tasks yet';

  @override
  String get emptyBody => 'Add a task to get started.';

  @override
  String emptyExampleCta(String title) {
    return 'Try: $title';
  }

  @override
  String get emptyAddExample => 'Add';

  @override
  String get actionNewTask => 'New task';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionSearch => 'Search';

  @override
  String get taskDeletedUndo => 'Task deleted';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get fieldReminder => 'Reminder';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldRecurrence => 'Repeat';

  @override
  String get fieldSubtasks => 'Subtasks';

  @override
  String get recurrenceNone => 'Does not repeat';

  @override
  String get recurrenceDaily => 'Daily';

  @override
  String get recurrenceWeekly => 'Weekly';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String recurrenceCustom(int n) {
    return 'Every $n days';
  }

  @override
  String get roomCreate => 'Create room';

  @override
  String get roomJoin => 'Join room';

  @override
  String get roomLeave => 'Leave room';

  @override
  String get roomCodeLabel => 'Room code';

  @override
  String get roomCodeHint => 'Enter a room code';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsAnalytics => 'Share anonymous analytics';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingDone => 'Get started';

  @override
  String get onboardingLinkGoogle => 'Link Google account';

  @override
  String get searchHint => 'Search tasks';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchResultsTitle => 'Results';

  @override
  String get searchEmpty => 'No tasks match your search.';

  @override
  String get a11yToggleComplete => 'Toggle complete';

  @override
  String get a11yCycleStatus => 'Change status';

  @override
  String get a11yTaskActions => 'Task actions';

  @override
  String get a11yExpandSubtasks => 'Show subtasks';

  @override
  String get a11yNewTask => 'Create a new task';

  @override
  String get a11yOpenSync => 'Sync and rooms';

  @override
  String get a11yOpenMenu => 'More';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get subtaskAddHint => 'Add a subtask';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get sheetNewTask => 'New task';

  @override
  String get sheetEditTask => 'Edit';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get titleRequired => 'Enter a title';

  @override
  String get tagAddHint => 'Add tag';

  @override
  String get categoryAddHint => 'Or type a category';

  @override
  String get recurrenceEveryNDays => 'Every N days';

  @override
  String get recurrenceIntervalLabel => 'Interval (days)';

  @override
  String get clear => 'Clear';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get pickTime => 'Pick a time';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncLocalExplainer =>
      'Your tasks stay on this device. Create or join a room to sync them with others in real time.';

  @override
  String get syncUnavailable => 'Sync isn\'t available on this platform.';

  @override
  String get roomNameLabel => 'Room name';

  @override
  String get roomNameHint => 'Name your room';

  @override
  String get roomMembers => 'Members';

  @override
  String get roomActivity => 'Activity';

  @override
  String get roomCodeCopied => 'Code copied';

  @override
  String get roomCopyCode => 'Copy code';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleMember => 'Member';

  @override
  String get activityEmpty => 'No activity yet.';

  @override
  String get activityCreated => 'added';

  @override
  String get activityUpdated => 'edited';

  @override
  String get activityCompleted => 'completed';

  @override
  String get activityDeleted => 'deleted';

  @override
  String get activityJoined => 'joined the room';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String timeHours(int n) {
    return '${n}h ago';
  }

  @override
  String timeDays(int n) {
    return '${n}d ago';
  }

  @override
  String get onboardingTitle1 => 'Plan your day with focus';

  @override
  String get onboardingBody1 =>
      'Capture tasks, set priorities and due dates, and track what\'s done — all offline-first.';

  @override
  String get onboardingTitle2 => 'Local or shared';

  @override
  String get onboardingBody2 =>
      'Keep tasks private on this device, or create a room to sync with others in real time.';

  @override
  String get onboardingTitle3 => 'You\'re signed in';

  @override
  String get onboardingBody3 =>
      'You\'re using an anonymous account. Link Google to keep your data across devices, or skip for now.';

  @override
  String get archiveEmpty => 'No archived tasks';

  @override
  String get actionUnarchive => 'Unarchive';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsLinkGoogle => 'Link Google';

  @override
  String get settingsLinkApple => 'Link Apple';

  @override
  String get accountAnonymous => 'Anonymous account';

  @override
  String get accountSignedIn => 'Signed in';

  @override
  String get deleteAccountConfirmTitle => 'Delete account?';

  @override
  String get deleteAccountConfirmBody =>
      'This permanently deletes your account and data. This cannot be undone.';

  @override
  String get exportTitle => 'Exported data';

  @override
  String get exportCopy => 'Copy';

  @override
  String get exportCopied => 'Copied to clipboard';

  @override
  String get actionClose => 'Close';

  @override
  String get menuArchive => 'Archive';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuView => 'View';

  @override
  String get menuShowArchive => 'Show Archive';
}
