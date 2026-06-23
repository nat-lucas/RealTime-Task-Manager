import 'package:get/get.dart';

import '../../core/services/analytics_service.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/tasks/data/local/app_database.dart';
import '../../features/tasks/presentation/bindings/home_binding.dart';
import '../../features/tasks/presentation/pages/archive_page.dart';
import '../../features/tasks/presentation/pages/home_page.dart';
import 'app_routes.dart';

/// Binding that provides the [SettingsController].
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        settings: Get.find<SettingsDao>(),
        taskDao: Get.find<TaskDao>(),
        analytics: Get.find<AnalyticsService>(),
        auth: Get.find<AuthController>(),
      ),
    );
  }
}

/// The full list of named pages and their bindings.
List<GetPage<dynamic>> get appPages => <GetPage<dynamic>>[
  GetPage(
    name: AppRoutes.onboarding,
    page: () => const OnboardingPage(),
    binding: OnboardingBinding(),
  ),
  GetPage(
    name: AppRoutes.home,
    page: () => const HomePage(),
    binding: HomeBinding(),
  ),
  GetPage(
    name: AppRoutes.archive,
    page: () => const ArchivePage(),
    binding: HomeBinding(),
  ),
  GetPage(
    name: AppRoutes.settings,
    page: () => const SettingsPage(),
    binding: SettingsBinding(),
  ),
];
