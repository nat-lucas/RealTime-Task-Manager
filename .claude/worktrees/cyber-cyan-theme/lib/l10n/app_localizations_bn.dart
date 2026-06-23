// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Orbit Plan';

  @override
  String get navHome => 'হোম';

  @override
  String get navArchive => 'আর্কাইভ';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get syncLocalOnly => 'শুধু লোকাল';

  @override
  String get syncSynced => 'সিঙ্ক হয়েছে';

  @override
  String syncSyncedRoom(String code) {
    return 'সিঙ্ক হয়েছে · $code';
  }

  @override
  String statsDoneOfTotal(int done, int total) {
    return '$total টির মধ্যে $done টি সম্পন্ন';
  }

  @override
  String statsToDo(int count) {
    return '$count টি করতে হবে';
  }

  @override
  String statsInProgress(int count) {
    return '$count টি চলমান';
  }

  @override
  String get filterAll => 'সব';

  @override
  String get filterTodo => 'করতে হবে';

  @override
  String get filterInProgress => 'চলমান';

  @override
  String get filterDone => 'সম্পন্ন';

  @override
  String get categoryWork => 'কাজ';

  @override
  String get categoryPersonal => 'ব্যক্তিগত';

  @override
  String get categoryHealth => 'স্বাস্থ্য';

  @override
  String get categoryLeisure => 'অবসর';

  @override
  String get categoryIdeas => 'আইডিয়া';

  @override
  String get priorityLow => 'কম';

  @override
  String get priorityMedium => 'মাঝারি';

  @override
  String get priorityHigh => 'বেশি';

  @override
  String get statusTodo => 'করতে হবে';

  @override
  String get statusInProgress => 'চলমান';

  @override
  String get statusDone => 'সম্পন্ন';

  @override
  String get emptyTitle => 'এখনও কোনো কাজ নেই';

  @override
  String get emptyBody => 'শুরু করতে একটি কাজ যোগ করুন।';

  @override
  String emptyExampleCta(String title) {
    return 'চেষ্টা করুন: $title';
  }

  @override
  String get emptyAddExample => 'যোগ করুন';

  @override
  String get actionNewTask => 'নতুন কাজ';

  @override
  String get actionEdit => 'সম্পাদনা';

  @override
  String get actionDelete => 'মুছুন';

  @override
  String get actionArchive => 'আর্কাইভ';

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionSave => 'সংরক্ষণ';

  @override
  String get actionUndo => 'পূর্বাবস্থা';

  @override
  String get actionSearch => 'অনুসন্ধান';

  @override
  String get taskDeletedUndo => 'কাজ মুছে ফেলা হয়েছে';

  @override
  String get fieldTitle => 'শিরোনাম';

  @override
  String get fieldDescription => 'বিবরণ';

  @override
  String get fieldDueDate => 'শেষ তারিখ';

  @override
  String get fieldReminder => 'অনুস্মারক';

  @override
  String get fieldTags => 'ট্যাগ';

  @override
  String get fieldRecurrence => 'পুনরাবৃত্তি';

  @override
  String get fieldSubtasks => 'উপ-কাজ';

  @override
  String get recurrenceNone => 'পুনরাবৃত্তি হয় না';

  @override
  String get recurrenceDaily => 'প্রতিদিন';

  @override
  String get recurrenceWeekly => 'সাপ্তাহিক';

  @override
  String get recurrenceMonthly => 'মাসিক';

  @override
  String recurrenceCustom(int n) {
    return 'প্রতি $n দিনে';
  }

  @override
  String get roomCreate => 'রুম তৈরি করুন';

  @override
  String get roomJoin => 'রুমে যোগ দিন';

  @override
  String get roomLeave => 'রুম ছাড়ুন';

  @override
  String get roomCodeLabel => 'রুম কোড';

  @override
  String get roomCodeHint => 'একটি রুম কোড লিখুন';

  @override
  String get settingsExport => 'আমার ডেটা রপ্তানি করুন';

  @override
  String get settingsDeleteAccount => 'অ্যাকাউন্ট মুছুন';

  @override
  String get settingsAnalytics => 'বেনামী বিশ্লেষণ শেয়ার করুন';

  @override
  String get settingsTheme => 'চেহারা';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get themeLight => 'হালকা';

  @override
  String get themeDark => 'গাঢ়';

  @override
  String get onboardingNext => 'পরবর্তী';

  @override
  String get onboardingSkip => 'এড়িয়ে যান';

  @override
  String get onboardingDone => 'শুরু করুন';

  @override
  String get onboardingLinkGoogle => 'Google অ্যাকাউন্ট যুক্ত করুন';

  @override
  String get searchHint => 'টাস্ক খুঁজুন';

  @override
  String get searchClear => 'সার্চ মুছুন';

  @override
  String get searchResultsTitle => 'ফলাফল';

  @override
  String get searchEmpty => 'আপনার সার্চের সাথে কোনো টাস্ক মেলেনি।';

  @override
  String get a11yToggleComplete => 'সম্পন্ন টগল করুন';

  @override
  String get a11yCycleStatus => 'স্ট্যাটাস পরিবর্তন করুন';

  @override
  String get a11yTaskActions => 'টাস্ক অ্যাকশন';

  @override
  String get a11yExpandSubtasks => 'সাবটাস্ক দেখান';

  @override
  String get a11yNewTask => 'নতুন টাস্ক তৈরি করুন';

  @override
  String get a11yOpenSync => 'সিঙ্ক ও রুম';

  @override
  String get a11yOpenMenu => 'আরও';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get subtaskAddHint => 'একটি সাবটাস্ক যোগ করুন';

  @override
  String dueOn(String date) {
    return 'শেষ তারিখ $date';
  }

  @override
  String get sheetNewTask => 'নতুন টাস্ক';

  @override
  String get sheetEditTask => 'সম্পাদনা';

  @override
  String get fieldCategory => 'ক্যাটাগরি';

  @override
  String get fieldPriority => 'অগ্রাধিকার';

  @override
  String get titleRequired => 'একটি শিরোনাম লিখুন';

  @override
  String get tagAddHint => 'ট্যাগ যোগ করুন';

  @override
  String get categoryAddHint => 'অথবা একটি ক্যাটাগরি টাইপ করুন';

  @override
  String get recurrenceEveryNDays => 'প্রতি N দিন';

  @override
  String get recurrenceIntervalLabel => 'ব্যবধান (দিন)';

  @override
  String get clear => 'মুছুন';

  @override
  String get pickDate => 'একটি তারিখ বাছুন';

  @override
  String get pickTime => 'একটি সময় বাছুন';

  @override
  String get syncTitle => 'সিঙ্ক';

  @override
  String get syncLocalExplainer =>
      'আপনার টাস্ক এই ডিভাইসে থাকে। রিয়েল টাইমে অন্যদের সাথে সিঙ্ক করতে একটি রুম তৈরি করুন বা যোগ দিন।';

  @override
  String get syncUnavailable => 'এই প্ল্যাটফর্মে সিঙ্ক উপলব্ধ নয়।';

  @override
  String get roomNameLabel => 'রুমের নাম';

  @override
  String get roomNameHint => 'আপনার রুমের নাম দিন';

  @override
  String get roomMembers => 'সদস্য';

  @override
  String get roomActivity => 'কার্যকলাপ';

  @override
  String get roomCodeCopied => 'কোড কপি হয়েছে';

  @override
  String get roomCopyCode => 'কোড কপি করুন';

  @override
  String get roleOwner => 'মালিক';

  @override
  String get roleMember => 'সদস্য';

  @override
  String get activityEmpty => 'এখনও কোনো কার্যকলাপ নেই।';

  @override
  String get activityCreated => 'যোগ করেছেন';

  @override
  String get activityUpdated => 'সম্পাদনা করেছেন';

  @override
  String get activityCompleted => 'সম্পন্ন করেছেন';

  @override
  String get activityDeleted => 'মুছে ফেলেছেন';

  @override
  String get activityJoined => 'রুমে যোগ দিয়েছেন';

  @override
  String get timeJustNow => 'এইমাত্র';

  @override
  String timeMinutes(int n) {
    return '$n মিনিট আগে';
  }

  @override
  String timeHours(int n) {
    return '$n ঘণ্টা আগে';
  }

  @override
  String timeDays(int n) {
    return '$n দিন আগে';
  }

  @override
  String get onboardingTitle1 => 'মনোযোগ দিয়ে আপনার দিন পরিকল্পনা করুন';

  @override
  String get onboardingBody1 =>
      'টাস্ক লিখুন, অগ্রাধিকার ও শেষ তারিখ সেট করুন এবং অগ্রগতি ট্র্যাক করুন — সবই অফলাইন-ফার্স্ট।';

  @override
  String get onboardingTitle2 => 'লোকাল বা শেয়ার্ড';

  @override
  String get onboardingBody2 =>
      'এই ডিভাইসে টাস্ক ব্যক্তিগত রাখুন, অথবা রিয়েল টাইমে অন্যদের সাথে সিঙ্ক করতে একটি রুম তৈরি করুন।';

  @override
  String get onboardingTitle3 => 'আপনি সাইন ইন করেছেন';

  @override
  String get onboardingBody3 =>
      'আপনি একটি বেনামী অ্যাকাউন্ট ব্যবহার করছেন। ডিভাইস জুড়ে ডেটা রাখতে Google যুক্ত করুন, অথবা আপাতত এড়িয়ে যান।';

  @override
  String get archiveEmpty => 'কোনো আর্কাইভ করা টাস্ক নেই';

  @override
  String get actionUnarchive => 'আর্কাইভ থেকে ফেরান';

  @override
  String get settingsPrivacy => 'গোপনীয়তা';

  @override
  String get settingsData => 'ডেটা';

  @override
  String get settingsAccount => 'অ্যাকাউন্ট';

  @override
  String get settingsLinkGoogle => 'Google যুক্ত করুন';

  @override
  String get settingsLinkApple => 'Apple যুক্ত করুন';

  @override
  String get accountAnonymous => 'বেনামী অ্যাকাউন্ট';

  @override
  String get accountSignedIn => 'সাইন ইন করা হয়েছে';

  @override
  String get deleteAccountConfirmTitle => 'অ্যাকাউন্ট মুছবেন?';

  @override
  String get deleteAccountConfirmBody =>
      'এটি স্থায়ীভাবে আপনার অ্যাকাউন্ট ও ডেটা মুছে দেবে। এটি ফেরানো যাবে না।';

  @override
  String get exportTitle => 'এক্সপোর্ট করা ডেটা';

  @override
  String get exportCopy => 'কপি করুন';

  @override
  String get exportCopied => 'ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String get actionClose => 'বন্ধ করুন';

  @override
  String get menuArchive => 'আর্কাইভ';

  @override
  String get menuSettings => 'সেটিংস';

  @override
  String get menuFile => 'ফাইল';

  @override
  String get menuEdit => 'সম্পাদনা';

  @override
  String get menuView => 'ভিউ';

  @override
  String get menuShowArchive => 'আর্কাইভ দেখান';
}
