import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../tasks/data/local/app_database.dart';

/// Settings key for the persisted theme mode.
const String kThemeModeKey = 'theme_mode';

/// Reactive theme-mode controller persisted in the drift settings table.
class ThemeController extends GetxController {
  ThemeController(this._settings);

  final SettingsDao _settings;

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final stored = await _settings.getValue(kThemeModeKey);
    themeMode.value = _parse(stored);
    Get.changeThemeMode(themeMode.value);
  }

  /// Sets and persists [mode], updating the live app theme.
  Future<void> setMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    await _settings.setValue(kThemeModeKey, _wire(mode));
  }

  ThemeMode _parse(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  String _wire(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}
