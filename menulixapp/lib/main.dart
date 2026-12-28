import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'firebase_options.dart';
import 'localizations/app_strings.dart';
import 'localizations/app_translations.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';
import 'view_models/app_settings_controller.dart';
import 'view_models/initial_binding.dart';
import 'views/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final preferencesService = PreferencesService();
  final initialThemeMode = await preferencesService.loadThemeMode();
  final initialLocale = await preferencesService.loadLocale();

  Get.put<PreferencesService>(preferencesService, permanent: true);
  Get.put<AppSettingsController>(
    AppSettingsController(
      preferencesService: preferencesService,
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
    ),
    permanent: true,
  );

  runApp(const MenulixApp());
}

/// Root widget configured with GetX named routes, themes, localization & RTL.
class MenulixApp extends StatelessWidget {
  const MenulixApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.isRegistered<AppSettingsController>()
        ? Get.find<AppSettingsController>()
        : null;

    if (settings == null) {
      return GetMaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(locale: const Locale('en')),
        darkTheme: AppTheme.dark(locale: const Locale('en')),
        themeMode: ThemeMode.light,
        translations: AppTranslations(),
        locale: const Locale('en'),
        fallbackLocale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.pages,
      );
    }

    return Obx(
      () => GetMaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: settings.currentLightTheme,
        darkTheme: settings.currentDarkTheme,
        themeMode: settings.themeMode.value,
        translations: AppTranslations(),
        locale: settings.locale.value,
        fallbackLocale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.pages,
      ),
    );
  }
}
