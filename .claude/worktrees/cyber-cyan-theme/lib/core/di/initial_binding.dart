import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../bootstrap.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/rooms/data/remote/room_firestore_source.dart';
import '../../features/rooms/data/repository/room_repository.dart';
import '../../features/rooms/presentation/controllers/room_controller.dart';
import '../../features/tasks/data/local/app_database.dart';
import '../../features/theme/theme_controller.dart';
import '../services/analytics_service.dart';
import '../services/connectivity_service.dart';
import '../services/crashlytics_service.dart';
import '../services/notification_service.dart';

/// Wires up app-wide singletons before the first route renders.
///
/// Firebase-dependent sources are created only when [firebaseEnabled].
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final enabled = firebaseEnabled;
    final firestore = enabled ? FirebaseFirestore.instance : null;

    final db = Get.put(AppDatabase(), permanent: true);
    Get.put(TaskDao(db), permanent: true);
    final settingsDao = Get.put(SettingsDao(db), permanent: true);

    final analytics = Get.put(
      AnalyticsService(
        analytics: enabled ? FirebaseAnalytics.instance : null,
        enabled: enabled,
      ),
      permanent: true,
    );
    Get.put(CrashlyticsService(enabled: enabled), permanent: true);
    Get.put(
      ConnectivityService(firestore: firestore, enabled: enabled)..start(),
      permanent: true,
    );

    final notifications = Get.put(NotificationService(), permanent: true);

    final authRepo = AuthRepository(
      auth: enabled ? FirebaseAuth.instance : null,
      firestore: firestore,
      firebaseEnabled: enabled,
    );
    final auth = Get.put(AuthController(authRepo), permanent: true);

    Get.put(ThemeController(settingsDao), permanent: true);

    final roomRepo = RoomRepository(
      settingsDao: settingsDao,
      remote: firestore != null ? RoomFirestoreSource(firestore) : null,
      firebaseEnabled: enabled,
    );
    Get.put(
      RoomController(repository: roomRepo, auth: auth, analytics: analytics),
      permanent: true,
    );

    // Notification taps route into the app via TaskController's scope.
    notifications.onSelectTask = (taskId) {
      pendingTaskId = taskId;
    };
  }
}
