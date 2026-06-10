import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/routing/app_pages.dart';
import 'core/theme/cosmic_theme.dart';

void main() {
  runApp(const OrbitPlanApp());
}
class OrbitPlanApp extends StatelessWidget {
  const OrbitPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Orbit Plan',
      debugShowCheckedModeBanner: false,
      theme: buildCosmicTheme(),
      themeMode: ThemeMode.dark,
      initialRoute: Routes.home,
      getPages: appPages,
    );
  }
}
