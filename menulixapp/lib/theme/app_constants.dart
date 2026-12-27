/// Application-wide behavioral and backend contract constants.
abstract final class AppConstants {
  static const String appName = 'Menulix';

  // Splash Screen
  static const Duration splashDuration = Duration(seconds: 5);
  static const Duration splashTickInterval = Duration(milliseconds: 50);

  // Auth / Login Validation
  static const int pinLength = 4;

  /// Reserved path segments from middleware.ts / lib/slug-validation.ts
  /// (Technical_Handover_Report.pdf — Section 2.4).
  static const Set<String> reservedSlugs = {
    'super-admin',
    'admin',
    'api',
    'assets',
    'data',
    '_next',
    'welcome',
    'login',
  };

  // Layout / Radii (Section 6)
  static const double cardRadius = 12.0;
  static const double inputRadius = 8.0;
  static const double maxFormWidth = 440.0;

  // Backend API Contract Paths (for Phase 02 integration)
  static const String apiAdminLogin = '/api/admin/login';
  static const String apiAdminLogout = '/api/admin/logout';
  static const String apiAdminCheckSession = '/api/admin/check-session';
  static const String apiRestaurantPublicData = '/data/restaurant';
}
