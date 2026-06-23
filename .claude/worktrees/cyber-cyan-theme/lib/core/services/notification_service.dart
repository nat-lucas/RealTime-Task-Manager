import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../features/tasks/data/models/task.dart';

/// Schedules and cancels local reminders for tasks.
///
/// `flutter_local_notifications` supports Android, iOS, macOS, and Linux. On
/// Windows the plugin is unsupported, so every method becomes a safe no-op.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _permissionRequested = false;

  /// Callback invoked with a task id when a reminder notification is tapped.
  void Function(String taskId)? onSelectTask;

  bool get _supported =>
      Platform.isAndroid ||
      Platform.isIOS ||
      Platform.isMacOS ||
      Platform.isLinux;

  /// Initializes the plugin and the local timezone database.
  Future<void> init() async {
    if (!_supported || _initialized) return;

    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linux = LinuxInitializationSettings(defaultActionName: 'Open');
    const settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
      linux: linux,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onSelectTask?.call(payload);
        }
      },
    );
    _initialized = true;
  }

  Future<void> _ensurePermission() async {
    if (_permissionRequested) return;
    _permissionRequested = true;
    if (Platform.isIOS || Platform.isMacOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } else if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  /// Schedules a reminder for [task] at its `reminderAt` time.
  ///
  /// Skips silently when the task has no reminder, the time is in the past, or
  /// the platform is unsupported.
  Future<void> scheduleReminder(Task task) async {
    if (!_supported) return;
    final reminderAt = task.reminderAt;
    if (reminderAt == null) return;
    if (reminderAt.isBefore(DateTime.now())) return;

    await init();
    await _ensurePermission();

    final scheduled = tz.TZDateTime.from(reminderAt, tz.local);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders',
        'Reminders',
        channelDescription: 'Task reminder notifications',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: _notificationId(task.id),
      title: task.title,
      body: task.description.isEmpty ? null : task.description,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: task.id,
    );
  }

  /// Cancels any scheduled reminder for [taskId].
  Future<void> cancel(String taskId) async {
    if (!_supported) return;
    await _plugin.cancel(id: _notificationId(taskId));
  }

  int _notificationId(String taskId) => taskId.hashCode & 0x7fffffff;
}
