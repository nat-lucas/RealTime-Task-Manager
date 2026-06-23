import 'package:get/get.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../rooms/presentation/controllers/room_controller.dart';
import '../../data/local/app_database.dart';
import '../../data/remote/task_firestore_source.dart';
import '../../data/repository/task_repository.dart';
import '../controllers/task_controller.dart';
import '../../../../bootstrap.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Provides the [TaskController] (and its repository) for the home surface.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    final enabled = firebaseEnabled;
    final repository = TaskRepository(
      taskDao: Get.find<TaskDao>(),
      remote: enabled ? TaskFirestoreSource(FirebaseFirestore.instance) : null,
      firebaseEnabled: enabled,
    );

    Get.lazyPut<TaskController>(
      () => TaskController(
        repository: repository,
        auth: Get.find<AuthController>(),
        room: Get.find<RoomController>(),
        analytics: Get.find<AnalyticsService>(),
        notifications: Get.find<NotificationService>(),
      ),
    );
  }
}
