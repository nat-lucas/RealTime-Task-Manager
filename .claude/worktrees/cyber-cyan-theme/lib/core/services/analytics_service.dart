import 'package:firebase_analytics/firebase_analytics.dart';

/// Thin wrapper over [FirebaseAnalytics] that honors the opt-out flag.
///
/// All logging is a no-op when analytics is unavailable or the user has opted
/// out. No personally identifying information is ever logged.
class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics, required this.enabled})
    : _analytics = analytics;

  final FirebaseAnalytics? _analytics;

  /// Whether the analytics backend is available on this platform.
  final bool enabled;

  bool _optedOut = false;

  /// Updates the user's opt-out preference.
  void setOptedOut(bool optedOut) {
    _optedOut = optedOut;
    if (enabled) {
      _analytics?.setAnalyticsCollectionEnabled(!optedOut);
    }
  }

  bool get _active => enabled && !_optedOut && _analytics != null;

  /// Logs that a task was created.
  Future<void> logTaskCreated() => _log('task_created');

  /// Logs that a task was completed.
  Future<void> logTaskCompleted() => _log('task_completed');

  /// Logs that a room was created.
  Future<void> logRoomCreated() => _log('room_created');

  /// Logs that a room was joined.
  Future<void> logRoomJoined() => _log('room_joined');

  /// Logs that onboarding was completed.
  Future<void> logOnboardingCompleted() => _log('onboarding_completed');

  Future<void> _log(String name) async {
    if (!_active) return;
    await _analytics!.logEvent(name: name);
  }
}
