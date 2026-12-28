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

  // Authentication & Session
  static const String signingInLabel = 'Signing in...';
  static const String logoutButton = 'Logout';
  static const String authenticatedTitle = 'Authenticated';
  static const String sessionActiveMessage =
      'Session verified for this restaurant. Dashboard will be added in Phase 03.';
  static const String sessionExpiredMessage =
      'Your session has expired. Please log in again.';
  static const String sessionMismatchError =
      'Authenticated session does not match the requested restaurant.';
  static const String missingSessionCookieError =
      'Server did not establish a valid session cookie.';

  // API Errors
  static const String badRequestError = 'Invalid login details. Please check your input.';
  static const String invalidPinError = 'Invalid PIN or restaurant slug.';
  static const String notFoundError = 'Restaurant not found or has no admin accounts.';
  static const String tooManyAttemptsError =
      'Too many login attempts. Please try again later.';
  static const String serverError =
      'A server error occurred. Please try again later.';
  static const String networkUnavailableError =
      'Unable to reach the server. Check your internet connection.';
  static const String requestTimeoutError =
      'The request timed out. Please try again.';
  static const String invalidResponseError =
      'Received an unexpected response from the server.';
}
