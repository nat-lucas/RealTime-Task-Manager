import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'bootstrap.dart';

/// Application entry point.
///
/// Runs inside a guarded zone so uncaught async errors are forwarded to
/// Crashlytics on supported platforms (a no-op on Linux / when Firebase is
/// unavailable).
void main() {
  runZonedGuarded(
    () async {
      final initialRoute = await bootstrap();
      runApp(OrbitPlanApp(initialRoute: initialRoute));
    },
    (error, stack) {
      if (firebaseEnabled) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
    },
  );
}
