import 'dart:async';
import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'app/routes/app_routes.dart';
import 'core/di/initial_binding.dart';
import 'firebase_options.dart';
import 'features/onboarding/presentation/onboarding_controller.dart';
import 'features/tasks/data/local/app_database.dart';

/// Whether Firebase initialized successfully on this platform.
///
/// `false` on Linux (no Firebase config) or when init throws; the app then
/// runs local-only against the drift cache.
bool firebaseEnabled = false;

/// Task id captured from a tapped notification, consumed once the app is up.
String? pendingTaskId;

/// Prepares all app-wide state: Firebase (guarded), DI, and the initial route.
///
/// Returns the route to show first based on onboarding completion.
Future<String> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initFirebase();

  // Register core singletons before the first frame so the app can read them.
  InitialBinding().dependencies();

  return _resolveInitialRoute();
}

Future<void> _initFirebase() async {
  if (_isLinux) {
    firebaseEnabled = false;
    return;
  }
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    _wireCrashlytics();
    firebaseEnabled = true;
  } catch (_) {
    firebaseEnabled = false;
  }
}

void _wireCrashlytics() {
  FlutterError.onError = (details) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}

Future<String> _resolveInitialRoute() async {
  final settings = Get.find<SettingsDao>();
  final done = await OnboardingController.isComplete(settings);
  return done ? AppRoutes.home : AppRoutes.onboarding;
}

bool get _isLinux {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.linux || Platform.isLinux;
}
