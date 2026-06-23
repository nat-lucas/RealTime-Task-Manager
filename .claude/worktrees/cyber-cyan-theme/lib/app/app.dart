import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/theme/theme_controller.dart';
import '../l10n/app_localizations.dart';
import 'routes/app_pages.dart';
import 'theme/app_theme.dart';

/// Root application widget for Orbit Plan.
///
/// Core singletons (including [ThemeController]) are registered in `bootstrap`
/// before this widget builds, so the theme can be read reactively here.
class OrbitPlanApp extends StatelessWidget {
  const OrbitPlanApp({super.key, required this.initialRoute});

  /// The first route to show, decided by onboarding completion in bootstrap.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(
      () => GetMaterialApp(
        title: 'Orbit Plan',
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: themeController.themeMode.value,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: initialRoute,
        getPages: appPages,
      ),
    );
  }
}
