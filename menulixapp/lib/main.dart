import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'localizations/app_strings.dart';
import 'theme/app_theme.dart';
import 'view_models/initial_binding.dart';
import 'views/app_pages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MenulixApp());
}

/// Root widget configured with GetX named routes and bindings.
class MenulixApp extends StatelessWidget {
  const MenulixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
