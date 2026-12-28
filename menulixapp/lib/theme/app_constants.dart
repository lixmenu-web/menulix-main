/// Application-wide behavioral and backend contract constants.
abstract final class AppConstants {
  static const String appName = 'Menulix';

  // Splash Screen
  static const Duration splashDuration = Duration(seconds: 5);
  static const Duration splashTickInterval = Duration(milliseconds: 50);

  // Password Policy
  static const int minPasswordLength = 8;

  // Layout / Radii
  static const double cardRadius = 12.0;
  static const double inputRadius = 8.0;
  static const double maxFormWidth = 440.0;

  // Backend API Configuration
  static const String defaultApiBaseUrl = 'https://menulix.netlify.app';
  static const String frontendBaseUrl = 'https://menulix-frontend.netlify.app';
  static const Duration apiTimeout = Duration(seconds: 15);

  // Backend API Contract Paths (Firebase Bearer Token protected)
  static const String apiAdminCheckSession = '/api/admin/check-session';

  static String apiAdminBootstrap(String slug) =>
      '/api/${Uri.encodeComponent(slug)}/admin/bootstrap';
}
