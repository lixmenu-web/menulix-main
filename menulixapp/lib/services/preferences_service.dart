import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_constants.dart';

/// Persists lightweight client preferences (theme mode & locale).
class PreferencesService {
  PreferencesService({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(AppConstants.prefThemeMode);
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(
      AppConstants.prefThemeMode,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<Locale> loadLocale() async {
    final prefs = await _ensurePrefs();
    final code = prefs.getString(AppConstants.prefLocaleCode);
    if (code == 'ar') {
      return const Locale('ar');
    }
    return const Locale('en');
  }

  Future<void> saveLocale(Locale locale) async {
    final prefs = await _ensurePrefs();
    final normalized = locale.languageCode == 'ar' ? 'ar' : 'en';
    await prefs.setString(AppConstants.prefLocaleCode, normalized);
  }
}
