/// Centralized UI strings for English admin chrome.
/// Per Technical_Handover_Report.pdf Section 14, admin UI chrome is English.
abstract final class AppStrings {
  // General
  static const String appName = 'Menulix';
  static const String tagline = 'Restaurant Admin Portal';

  // Splash
  static const String splashLoadingLabel = 'Preparing your workspace...';

  // Login
  static const String loginTitle = 'Admin Login';
  static const String loginSubtitle =
      'Enter your restaurant slug and 4-digit PIN to continue.';
  static const String restaurantSlugLabel = 'Restaurant Slug';
  static const String restaurantSlugHint = 'e.g. sample-bistro';
  static const String restaurantSlugHelper =
      'Lowercase letters, numbers, and hyphens only.';
  static const String pinLabel = '4-Digit PIN';
  static const String pinHint = 'Enter your 4-digit PIN';
  static const String loginButton = 'Login';
  static const String showPinTooltip = 'Show PIN';
  static const String hidePinTooltip = 'Hide PIN';
  static const String sessionHint =
      'Protected by restaurant-scoped PIN authentication.';

  // Validation
  static const String slugRequiredError = 'Restaurant slug is required.';
  static const String slugInvalidFormatError =
      'Use lowercase letters, numbers, and hyphens only.';
  static const String slugReservedError =
      'This slug is reserved and cannot be used.';
  static const String pinRequiredError = 'Please enter your 4-digit PIN.';
  static const String pinLengthError = 'PIN must be exactly 4 digits.';

  // Phase 01 notice (no backend connected yet)
  static const String phaseOneNoticeTitle = 'Validation Passed';
  static const String phaseOneNoticeMessage =
      'Login UI is ready. Backend authentication will be connected in Phase 02.';
}
