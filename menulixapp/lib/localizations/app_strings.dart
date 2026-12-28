/// Centralized UI strings for English admin chrome.
abstract final class AppStrings {
  // General
  static const String appName = 'Menulix';
  static const String tagline = 'Restaurant Admin Portal';

  // Splash
  static const String splashLoadingLabel = 'Preparing your workspace...';

  // Login
  static const String loginTitle = 'Admin Login';
  static const String loginSubtitle =
      'Sign in with your Menulix account to continue.';
  static const String loginButton = 'Sign In';
  static const String continueWithGoogle = 'Continue with Google';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccountPrompt = "Don't have an account?";
  static const String createAccountLink = 'Create Account';
  static const String orDivider = 'OR';

  // Registration
  static const String registerTitle = 'Create Account';
  static const String registerSubtitle =
      'Register your Restaurant Admin account with Menulix.';
  static const String registerButton = 'Create Account';
  static const String haveAccountPrompt = 'Already have an account?';
  static const String signInLink = 'Sign In';

  // Fields
  static const String fullNameLabel = 'Full Name';
  static const String fullNameHint = 'Enter your full name';
  static const String emailLabel = 'Email Address';
  static const String emailHint = 'you@restaurant.com';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordHint = 'Re-enter your password';
  static const String showPasswordTooltip = 'Show password';
  static const String hidePasswordTooltip = 'Hide password';

  // Verification / Reset / Auth Status
  static const String sessionHint =
      'Secured with Firebase Authentication and Menulix authorization.';
  static const String verifyEmailTitle = 'Verify Your Email';
  static const String verifyEmailSentMessage =
      'A verification link has been sent to your email. Please verify your email before signing in.';
  static const String emailNotVerifiedMessage =
      'Your email is not verified yet. Please check your inbox and verify your account.';
  static const String resendVerification = 'Resend Verification Email';
  static const String verificationResentMessage =
      'Verification email resent. Please check your inbox.';
  static const String passwordResetTitle = 'Password Reset Sent';
  static const String passwordResetSentMessage =
      'If an account exists for that email, a password reset link has been sent.';
  static const String pendingOnboardingTitle = 'Onboarding Pending';
  static const String pendingOnboardingMessage =
      'Your account is verified, but it is not yet linked to a restaurant. Please contact a Menulix Super Admin or complete restaurant onboarding.';
  static const String authenticatedTitle = 'Authorized';
  static const String sessionActiveMessage =
      'Session verified for this restaurant. Dashboard will be added in Phase 03.';
  static const String logoutButton = 'Logout';

  // Validation
  static const String nameRequiredError = 'Full name is required.';
  static const String nameTooShortError =
      'Full name must be at least 2 characters.';
  static const String emailRequiredError = 'Email address is required.';
  static const String emailInvalidError = 'Enter a valid email address.';
  static const String passwordRequiredError = 'Password is required.';
  static const String passwordTooShortError =
      'Password must be at least 8 characters.';
  static const String confirmPasswordRequiredError =
      'Please confirm your password.';
  static const String passwordsDoNotMatchError = 'Passwords do not match.';

  // Auth & API Errors
  static const String invalidCredentialsError =
      'Invalid email or password.';
  static const String emailAlreadyInUseError =
      'An account with this email already exists.';
  static const String weakPasswordError =
      'Password is too weak. Use at least 8 characters with letters and numbers.';
  static const String userDisabledError =
      'This account has been disabled.';
  static const String tooManyRequestsError =
      'Too many attempts. Please try again later.';
  static const String googleSignInCancelledError =
      'Google Sign-In was cancelled.';
  static const String googleSignInFailedError =
      'Google Sign-In failed. Please try again.';
  static const String sessionExpiredMessage =
      'Your session has expired. Please sign in again.';
  static const String adminNotAuthorizedError =
      'Your account is not authorized to manage a restaurant yet.';
  static const String sessionMismatchError =
      'Your account does not have access to this restaurant.';
  static const String serverError =
      'A server error occurred. Please try again later.';
  static const String networkUnavailableError =
      'Unable to reach the server. Check your internet connection.';
  static const String requestTimeoutError =
      'The request timed out. Please try again.';
  static const String invalidResponseError =
      'Received an unexpected response from the server.';
}
