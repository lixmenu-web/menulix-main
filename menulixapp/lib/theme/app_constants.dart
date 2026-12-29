/// Application-wide behavioral, layout, and backend contract constants.
abstract final class AppConstants {
  static const String appName = 'Menulix';

  // Local Preference Keys
  static const String prefThemeMode = 'menulix_theme_mode';
  static const String prefLocaleCode = 'menulix_locale_code';

  // Splash Screen
  static const Duration splashDuration = Duration(seconds: 5);
  static const Duration splashTickInterval = Duration(milliseconds: 50);

  // Password Policy
  static const int minPasswordLength = 8;

  // Layout Spacing Scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 20.0;
  static const double space2xl = 24.0;
  static const double space3xl = 32.0;

  // Corner Radii (UI Kit)
  static const double buttonRadius = 14.0;
  static const double inputRadius = 12.0;
  static const double cardRadius = 16.0;
  static const double dialogRadius = 20.0;
  static const double chipRadius = 999.0;
  static const double maxFormWidth = 440.0;

  // Component Heights
  static const double buttonHeight = 52.0;
  static const double bottomNavHeight = 68.0;

  // Backend API Configuration
  static const String defaultApiBaseUrl = 'https://menulix.netlify.app/';
  static const String frontendBaseUrl = 'https://menulix-frontend.netlify.app';
  static const Duration apiTimeout = Duration(seconds: 15);

  // Backend API Contract Paths (Firebase Bearer Token protected)
  static const String apiAdminCheckSession = '/api/admin/check-session';

  static String apiAdminBootstrap(String slug) =>
      '/api/${Uri.encodeComponent(slug)}/admin/bootstrap';
}
