import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Helpers around [FirebaseCrashlytics] that no-op when unavailable.
///
/// The global `FlutterError.onError` / `PlatformDispatcher.onError` hooks are
/// wired in `bootstrap.dart`; this service offers convenience recording.
class CrashlyticsService {
  CrashlyticsService({required this.enabled});

  /// Whether Crashlytics is available on this platform.
  final bool enabled;

  FirebaseCrashlytics? get _instance =>
      enabled ? FirebaseCrashlytics.instance : null;

  /// Records a non-fatal [error] with its [stackTrace].
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {
    final instance = _instance;
    if (instance == null) return;
    await instance.recordError(error, stackTrace, fatal: fatal);
  }

  /// Logs a breadcrumb [message] for the next crash report.
  Future<void> log(String message) async {
    await _instance?.log(message);
  }
}
