import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/services/analytics_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tasks/data/local/app_database.dart';

/// Settings key for the analytics opt-out flag.
const String kAnalyticsOptOutKey = 'analytics_opt_out';

/// Owns user-facing settings: analytics opt-out, data export, account delete.
class SettingsController extends GetxController {
  SettingsController({
    required SettingsDao settings,
    required TaskDao taskDao,
    required AnalyticsService analytics,
    required AuthController auth,
  }) : _settings = settings,
       _taskDao = taskDao,
       _analytics = analytics,
       _auth = auth;

  final SettingsDao _settings;
  final TaskDao _taskDao;
  final AnalyticsService _analytics;
  final AuthController _auth;

  final RxBool analyticsOptOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final stored = await _settings.getValue(kAnalyticsOptOutKey);
    final optedOut = stored == 'true';
    analyticsOptOut.value = optedOut;
    _analytics.setOptedOut(optedOut);
  }

  /// Sets and persists the analytics opt-out preference.
  Future<void> setAnalyticsOptOut(bool optedOut) async {
    analyticsOptOut.value = optedOut;
    _analytics.setOptedOut(optedOut);
    await _settings.setValue(kAnalyticsOptOutKey, optedOut.toString());
  }

  /// Exports the user's personal cached tasks as a pretty-printed JSON string.
  Future<String> exportData() async {
    final personal = await _taskDao.getByScope('personal:${_auth.uid}');
    final payload = <String, dynamic>{
      'exportedAt': DateTime.now().toIso8601String(),
      'uid': _auth.uid,
      'tasks': personal.map((t) => t.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Deletes the account and all associated data.
  Future<void> deleteAccount() => _auth.deleteAccount();
}
