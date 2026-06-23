import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// The application name and wordmark.
  ///
  /// In en, this message translates to:
  /// **'Orbit Plan'**
  String get appTitle;

  /// Bottom navigation label for the home/tasks tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for the archive tab.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get navArchive;

  /// Bottom navigation label for the settings tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Sync status shown when data lives only on this device.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncLocalOnly;

  /// Sync status shown when data is synced to a room.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// Sync status with the active room code.
  ///
  /// In en, this message translates to:
  /// **'Synced · {code}'**
  String syncSyncedRoom(String code);

  /// Summary of completed versus total tasks.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String statsDoneOfTotal(int done, int total);

  /// Count of tasks not yet started.
  ///
  /// In en, this message translates to:
  /// **'{count} to do'**
  String statsToDo(int count);

  /// Count of tasks currently in progress.
  ///
  /// In en, this message translates to:
  /// **'{count} in progress'**
  String statsInProgress(int count);

  /// Filter chip showing all tasks.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Filter chip showing tasks to do.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get filterTodo;

  /// Filter chip showing in-progress tasks.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get filterInProgress;

  /// Filter chip showing completed tasks.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// Task category: work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// Task category: personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// Task category: health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// Task category: leisure.
  ///
  /// In en, this message translates to:
  /// **'Leisure'**
  String get categoryLeisure;

  /// Task category: ideas.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get categoryIdeas;

  /// Task priority: low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// Task priority: medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// Task priority: high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// Task status: not started.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get statusTodo;

  /// Task status: in progress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// Task status: completed.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// Empty-state title when there are no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get emptyTitle;

  /// Empty-state body prompting the user to add a task.
  ///
  /// In en, this message translates to:
  /// **'Add a task to get started.'**
  String get emptyBody;

  /// Suggested example task in the empty state.
  ///
  /// In en, this message translates to:
  /// **'Try: {title}'**
  String emptyExampleCta(String title);

  /// Button to add the suggested example task.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get emptyAddExample;

  /// Action to create a new task.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get actionNewTask;

  /// Action to edit an item.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// Action to delete an item.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Action to archive an item.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// Action to cancel and dismiss.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Action to save changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Action to undo the last change.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// Action to search tasks.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// Snackbar message shown after a task is deleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeletedUndo;

  /// Form field label for the task title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// Form field label for the task description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Form field label for the due date.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// Form field label for the reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get fieldReminder;

  /// Form field label for tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get fieldTags;

  /// Form field label for the recurrence rule.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get fieldRecurrence;

  /// Form field label for subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get fieldSubtasks;

  /// Recurrence option: no repeat.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get recurrenceNone;

  /// Recurrence option: every day.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recurrenceDaily;

  /// Recurrence option: every week.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurrenceWeekly;

  /// Recurrence option: every month.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// Recurrence option: a custom interval in days.
  ///
  /// In en, this message translates to:
  /// **'Every {n} days'**
  String recurrenceCustom(int n);

  /// Action to create a sync room.
  ///
  /// In en, this message translates to:
  /// **'Create room'**
  String get roomCreate;

  /// Action to join a sync room.
  ///
  /// In en, this message translates to:
  /// **'Join room'**
  String get roomJoin;

  /// Action to leave the current sync room.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get roomLeave;

  /// Label for the room code field.
  ///
  /// In en, this message translates to:
  /// **'Room code'**
  String get roomCodeLabel;

  /// Hint text for the room code field.
  ///
  /// In en, this message translates to:
  /// **'Enter a room code'**
  String get roomCodeHint;

  /// Settings action to export user data.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExport;

  /// Settings action to delete the account.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Settings toggle for anonymous analytics sharing.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous analytics'**
  String get settingsAnalytics;

  /// Settings section for theme/appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// Theme option following the system setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme option: light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option: dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Onboarding action to advance to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Onboarding action to skip the intro.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Onboarding action to finish and enter the app.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingDone;

  /// Onboarding action to link a Google account.
  ///
  /// In en, this message translates to:
  /// **'Link Google account'**
  String get onboardingLinkGoogle;

  /// Hint text for the task search field.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get searchHint;

  /// Semantic label for the search clear button.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Header above search results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchResultsTitle;

  /// Shown when a search returns no results.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your search.'**
  String get searchEmpty;

  /// Semantic label for the task completion checkbox.
  ///
  /// In en, this message translates to:
  /// **'Toggle complete'**
  String get a11yToggleComplete;

  /// Semantic label for the tappable status chip.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get a11yCycleStatus;

  /// Semantic label for the task overflow menu.
  ///
  /// In en, this message translates to:
  /// **'Task actions'**
  String get a11yTaskActions;

  /// Semantic label for the subtask disclosure toggle.
  ///
  /// In en, this message translates to:
  /// **'Show subtasks'**
  String get a11yExpandSubtasks;

  /// Semantic label for the new task button.
  ///
  /// In en, this message translates to:
  /// **'Create a new task'**
  String get a11yNewTask;

  /// Semantic label for the sync/room button.
  ///
  /// In en, this message translates to:
  /// **'Sync and rooms'**
  String get a11yOpenSync;

  /// Semantic label for the overflow menu button.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get a11yOpenMenu;

  /// Compact subtask completion count.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String subtaskProgress(int done, int total);

  /// Hint for the inline subtask add field.
  ///
  /// In en, this message translates to:
  /// **'Add a subtask'**
  String get subtaskAddHint;

  /// Due date label on a task card.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// Header for the create-task sheet.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get sheetNewTask;

  /// Header for the edit-task sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get sheetEditTask;

  /// Form field label for the task category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// Form field label for the task priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// Validation message when the title is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get titleRequired;

  /// Hint for the tag input field.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get tagAddHint;

  /// Hint for the free-text category field.
  ///
  /// In en, this message translates to:
  /// **'Or type a category'**
  String get categoryAddHint;

  /// Recurrence option label for a custom day interval.
  ///
  /// In en, this message translates to:
  /// **'Every N days'**
  String get recurrenceEveryNDays;

  /// Label for the custom recurrence interval field.
  ///
  /// In en, this message translates to:
  /// **'Interval (days)'**
  String get recurrenceIntervalLabel;

  /// Generic clear action.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Hint to choose a date.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// Hint to choose a time.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTime;

  /// Title of the sync/rooms panel.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// Explainer shown when no room is active.
  ///
  /// In en, this message translates to:
  /// **'Your tasks stay on this device. Create or join a room to sync them with others in real time.'**
  String get syncLocalExplainer;

  /// Shown when cloud sync is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Sync isn\'t available on this platform.'**
  String get syncUnavailable;

  /// Label for the room name field.
  ///
  /// In en, this message translates to:
  /// **'Room name'**
  String get roomNameLabel;

  /// Hint for the room name field.
  ///
  /// In en, this message translates to:
  /// **'Name your room'**
  String get roomNameHint;

  /// Header for the member list.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get roomMembers;

  /// Header for the activity feed.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get roomActivity;

  /// Confirmation that the room code was copied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get roomCodeCopied;

  /// Semantic label for copying the room code.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get roomCopyCode;

  /// Member role: owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// Member role: member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// Shown when the activity feed is empty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get activityEmpty;

  /// Activity verb: task created.
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get activityCreated;

  /// Activity verb: task updated.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get activityUpdated;

  /// Activity verb: task completed.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get activityCompleted;

  /// Activity verb: task deleted.
  ///
  /// In en, this message translates to:
  /// **'deleted'**
  String get activityDeleted;

  /// Activity phrase: member joined.
  ///
  /// In en, this message translates to:
  /// **'joined the room'**
  String get activityJoined;

  /// Relative time: under a minute ago.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// Relative time in minutes.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String timeMinutes(int n);

  /// Relative time in hours.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String timeHours(int n);

  /// Relative time in days.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String timeDays(int n);

  /// Onboarding page 1 title.
  ///
  /// In en, this message translates to:
  /// **'Plan your day with focus'**
  String get onboardingTitle1;

  /// Onboarding page 1 body.
  ///
  /// In en, this message translates to:
  /// **'Capture tasks, set priorities and due dates, and track what\'s done — all offline-first.'**
  String get onboardingBody1;

  /// Onboarding page 2 title.
  ///
  /// In en, this message translates to:
  /// **'Local or shared'**
  String get onboardingTitle2;

  /// Onboarding page 2 body.
  ///
  /// In en, this message translates to:
  /// **'Keep tasks private on this device, or create a room to sync with others in real time.'**
  String get onboardingBody2;

  /// Onboarding page 3 title.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in'**
  String get onboardingTitle3;

  /// Onboarding page 3 body.
  ///
  /// In en, this message translates to:
  /// **'You\'re using an anonymous account. Link Google to keep your data across devices, or skip for now.'**
  String get onboardingBody3;

  /// Empty state for the archive screen.
  ///
  /// In en, this message translates to:
  /// **'No archived tasks'**
  String get archiveEmpty;

  /// Action to restore an archived task.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get actionUnarchive;

  /// Settings section for privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Settings section for data management.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// Settings section for account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Settings action to link a Google account.
  ///
  /// In en, this message translates to:
  /// **'Link Google'**
  String get settingsLinkGoogle;

  /// Settings action to link an Apple account.
  ///
  /// In en, this message translates to:
  /// **'Link Apple'**
  String get settingsLinkApple;

  /// Status shown for an unlinked, anonymous account.
  ///
  /// In en, this message translates to:
  /// **'Anonymous account'**
  String get accountAnonymous;

  /// Status shown for a linked account.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get accountSignedIn;

  /// Title of the delete-account confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountConfirmTitle;

  /// Body of the delete-account confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and data. This cannot be undone.'**
  String get deleteAccountConfirmBody;

  /// Title of the data export dialog.
  ///
  /// In en, this message translates to:
  /// **'Exported data'**
  String get exportTitle;

  /// Action to copy exported data.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get exportCopy;

  /// Confirmation that data was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get exportCopied;

  /// Action to close a dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Overflow menu item to open the archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get menuArchive;

  /// Overflow menu item to open settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// macOS menu bar: File menu.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuFile;

  /// macOS menu bar: Edit menu.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// macOS menu bar: View menu.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuView;

  /// macOS menu bar: show archive item.
  ///
  /// In en, this message translates to:
  /// **'Show Archive'**
  String get menuShowArchive;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
