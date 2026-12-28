import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/preferences_service.dart';
import '../theme/app_theme.dart';

/// App-wide controller managing Light/Dark theme and English/Arabic RTL locale.
class AppSettingsController extends GetxController {
  AppSettingsController({
    required PreferencesService preferencesService,
    ThemeMode initialThemeMode = ThemeMode.light,
    Locale initialLocale = const Locale('en'),
  })  : _preferencesService = preferencesService,
        themeMode = initialThemeMode.obs,
        locale = initialLocale.obs;

  final PreferencesService _preferencesService;

  final Rx<ThemeMode> themeMode;
  final Rx<Locale> locale;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;
  bool get isArabic => locale.value.languageCode == 'ar';

  ThemeData get currentLightTheme => AppTheme.light(locale: locale.value);
  ThemeData get currentDarkTheme => AppTheme.dark(locale: locale.value);

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    if (Get.key.currentState != null) {
      Get.changeThemeMode(mode);
    }
    await _preferencesService.saveThemeMode(mode);
  }

  Future<void> toggleThemeMode() {
    return setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setLocale(Locale nextLocale) async {
    final normalized = nextLocale.languageCode == 'ar'
        ? const Locale('ar')
        : const Locale('en');
    locale.value = normalized;
    if (Get.key.currentState != null) {
      Get.updateLocale(normalized);
    }
    await _preferencesService.saveLocale(normalized);
  }

  Future<void> toggleLanguage() {
    return setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }
}
