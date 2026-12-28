import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:menulixapp/localizations/app_translations.dart';
import 'package:menulixapp/services/preferences_service.dart';
import 'package:menulixapp/theme/app_assets.dart';
import 'package:menulixapp/theme/app_colors.dart';
import 'package:menulixapp/theme/app_theme.dart';
import 'package:menulixapp/view_models/app_settings_controller.dart';
import 'package:menulixapp/widgets/menulix_bottom_nav_bar.dart';
import 'package:menulixapp/widgets/menulix_card.dart';
import 'package:menulixapp/widgets/menulix_dialog.dart';
import 'package:menulixapp/widgets/menulix_text_field.dart';
import 'package:menulixapp/widgets/primary_button.dart';
import 'package:menulixapp/widgets/status_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  AppTypography.useGoogleFonts = false;
  Get.testMode = true;

  tearDown(() {
    Get.reset();
  });

  group('Design System Tokens', () {
    test('brand colors match approved Menulix UI Kit', () {
      expect(AppColors.deepPurple, const Color(0xFF3A0253));
      expect(AppColors.mediumPurple, const Color(0xFF6B21A8));
      expect(AppColors.accentOrange, const Color(0xFFF59651));
      expect(AppColors.creamGold, const Color(0xFFFBD299));
    });

    test('asset paths point to existing repository image names', () {
      expect(AppAssets.logoLight, 'assets/images/logo_menu.png');
      expect(AppAssets.logoDark, 'assets/images/menulix_logo.png');
      expect(AppAssets.logo, AppAssets.logoLight);
    });

    test('light and dark themes configure correct brightness and primary', () {
      final light = AppTheme.light(locale: const Locale('en'));
      final dark = AppTheme.dark(locale: const Locale('ar'));

      expect(light.brightness, Brightness.light);
      expect(light.colorScheme.primary, AppColors.mediumPurple);
      expect(dark.brightness, Brightness.dark);
      expect(dark.colorScheme.primary, AppColors.mediumPurple);
    });
  });

  group('Preferences & AppSettingsController', () {
    test('persists and restores theme mode and locale', () async {
      SharedPreferences.setMockInitialValues({});
      final service = PreferencesService();

      expect(await service.loadThemeMode(), ThemeMode.light);
      expect(await service.loadLocale(), const Locale('en'));

      final controller = AppSettingsController(preferencesService: service);
      await controller.toggleThemeMode();
      await controller.toggleLanguage();

      expect(controller.isDarkMode, isTrue);
      expect(controller.isArabic, isTrue);

      final reloadedService = PreferencesService();
      expect(await reloadedService.loadThemeMode(), ThemeMode.dark);
      expect(await reloadedService.loadLocale(), const Locale('ar'));
    });

    test('translations contain English and Arabic keys', () {
      final translations = AppTranslations().keys;
      expect(translations.containsKey('en'), isTrue);
      expect(translations.containsKey('ar'), isTrue);
      expect(translations['en']!['sign_in'], 'Sign In');
      expect(translations['ar']!['sign_in'], 'تسجيل الدخول');
      expect(translations['en']!.length, translations['ar']!.length);
    });
  });

  group('UI Kit Components', () {
    testWidgets('renders all button variants, banners, fields, card & nav bar',
        (tester) async {
      final textCtrl = TextEditingController();
      final passCtrl = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  MenulixButton(
                    label: 'Primary',
                    onPressed: () {},
                    variant: MenulixButtonVariant.primary,
                  ),
                  MenulixButton(
                    label: 'Secondary',
                    onPressed: () {},
                    variant: MenulixButtonVariant.secondary,
                  ),
                  MenulixButton(
                    label: 'Accent',
                    onPressed: () {},
                    variant: MenulixButtonVariant.accent,
                  ),
                  MenulixButton(
                    label: 'Soft',
                    onPressed: () {},
                    variant: MenulixButtonVariant.soft,
                  ),
                  const StatusBanner(
                    title: 'Success',
                    message: 'Saved.',
                    type: StatusBannerType.success,
                  ),
                  const StatusBanner(
                    title: 'Error',
                    message: 'Failed.',
                    type: StatusBannerType.error,
                  ),
                  const StatusBanner(
                    title: 'Info',
                    message: 'Editable anytime.',
                    type: StatusBannerType.info,
                  ),
                  MenulixTextField(
                    label: 'Field',
                    controller: textCtrl,
                    hintText: 'Enter value',
                  ),
                  MenulixPasswordField(
                    label: 'Password',
                    controller: passCtrl,
                    obscureText: true,
                    onToggleVisibility: () {},
                  ),
                  MenulixDropdownField<String>(
                    label: 'Category',
                    hintText: 'Select',
                    items: const [
                      DropdownMenuItem(value: 'a', child: Text('Mains')),
                    ],
                    onChanged: (_) {},
                  ),
                  const MenulixCard(child: Text('Card body')),
                  const MenulixGradientCard(child: Text('Hero card')),
                  const MenulixLoadingIndicator(label: 'Loading'),
                ],
              ),
            ),
            bottomNavigationBar: MenulixBottomNavBar(
              currentIndex: 0,
              onTap: (_) {},
              items: const [
                MenulixNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                ),
                MenulixNavItem(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book_rounded,
                  label: 'Menu',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Secondary'), findsOneWidget);
      expect(find.text('Accent'), findsOneWidget);
      expect(find.text('Soft'), findsOneWidget);
      expect(find.text('Success'), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);

      textCtrl.dispose();
      passCtrl.dispose();
    });
  });
}
