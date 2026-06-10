import 'package:get/get.dart';

import '../../data/local/app_database.dart';
import '../../data/remote/sync_api.dart';
import '../../data/repository/task_repository.dart';
import '../controllers/sync_controller.dart';
import '../controllers/task_controller.dart';

/// Wires the data layer and controllers for the home route.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    final db = Get.put(AppDatabase(), permanent: true);
    final api = Get.put(SyncApi(), permanent: true);
    final repository = Get.put(TaskRepository(db, api), permanent: true);
    Get.put(TaskController(repository));
    Get.put(SyncController(repository));
  }
}
