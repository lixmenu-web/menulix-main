/// Centralized UI strings for English admin chrome.
abstract final class AppStrings {
  // General
  static const String appName = 'Menulix';
  static const String tagline = 'Restaurant Admin Portal';

  // Splash
  static const String splashTagline = 'Smart menu. Stronger business.';
  static const String splashLoadingLabel = 'Loading your digital menu...';

  // Login
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle = 'Sign in to manage your restaurant.';
  static const String loginButton = 'Sign In';
  static const String continueWithGoogle = 'Continue with Google';
  static const String forgotPassword = 'Forgot password?';
  static const String noAccountPrompt = 'New to Menulix?';
  static const String createAccountLink = 'Create an account';
  static const String orDivider = 'or continue with';

  // Registration
  static const String registerAppBarTitle = 'Register & Profile';
  static const String registerStepEyebrow = 'STEP 01 OF 02';
  static const String registerTitle = 'Create your account';
  static const String registerSubtitle =
      'Set up your owner profile to get started.';
  static const String registerPasswordHelper =
      'Use at least eight characters.';
  static const String registerButton = 'Register';
  static const String haveAccountPrompt = 'Already have an account?';
  static const String signInLink = 'Sign In';

  // Forgot Password & Check Email
  static const String forgotPasswordAppBarTitle = 'Forgot Password';
  static const String forgotPasswordTitle = 'Reset your password';
  static const String forgotPasswordSubtitle =
      'Enter the email address you use for Menulix.';
  static const String sendResetLinkButton = 'Send reset link';
  static const String backToSignInButton = 'Back to sign in';
  static const String checkEmailAppBarTitle = 'Reset Password';
  static const String checkEmailEyebrow = 'PASSWORD RECOVERY';
  static const String checkEmailTitle = 'Check your email';
  static const String checkEmailSubtitle =
      "If an account exists for that email, you'll receive a link to reset your password.";
  static const String didNotGetEmailTitle = "Didn't get an email?";
  static const String didNotGetEmailBody =
      'Check your spam folder or go back and try a different address.';

  // Fields
  static const String fullNameLabel = 'Full name';
  static const String fullNameHint = 'Enter your full name';
  static const String emailLabel = 'Email';
  static const String emailHint = 'name@example.com';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String choosePasswordHint = 'Choose a password';
  static const String confirmPasswordLabel = 'Confirm password';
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
  static const String restaurantNameRequiredError =
      'Restaurant name is required.';

  // Phase 2 — Restaurant Registration
  static const String restaurantRegAppBarTitle = 'Restaurant Registration';
  static const String restaurantRegStepEyebrow = 'STEP 02 OF 02';
  static const String restaurantRegTitle = 'Your restaurant';
  static const String restaurantRegSubtitle =
      'Add the details guests will see on your digital menu.';
  static const String uploadLogoTitle = 'Upload restaurant logo';
  static const String uploadLogoSubtitle = 'PNG or JPG';
  static const String restaurantNameLabel = 'Restaurant name';
  static const String restaurantNameHint = 'Enter restaurant name';
  static const String cuisineTypeLabel = 'Cuisine type';
  static const String cuisineTypeHint = 'Select cuisine type';
  static const String contactPhoneLabel = 'Contact phone';
  static const String contactPhoneHint = 'Enter phone number';
  static const String locationLabel = 'Location';
  static const String locationHint = 'Select location';
  static const String restaurantRegInfo =
      'Your restaurant details appear in Restaurant Profile.';
  static const String restaurantRegPendingNotice =
      'Your account is verified, but creating or linking a new restaurant requires a Menulix Super Admin.';
  static const String saveAndContinueButton = 'Save & Continue';
  static const String restaurantSavedMessage =
      'Restaurant details saved successfully.';

  // Phase 2 — Owner Dashboard
  static const String ownerWorkspaceEyebrow = 'OWNER WORKSPACE';
  static const String dashboardWelcomeTitle = 'Welcome back!';
  static const String dashboardProfileEyebrow = 'RESTAURANT PROFILE';
  static const String dashboardLiveBadge = 'Live';
  static const String dashboardPublishedSubtitle =
      'Your digital menu is published.';
  static const String viewRestaurantProfile = 'View restaurant profile';
  static const String quickActionsTitle = 'Quick actions';
  static const String quickActionTemplates = 'Templates';
  static const String quickActionQr = 'Your QR';
  static const String quickActionInsights = 'Insights';
  static const String quickActionPreview = 'Preview';
  static const String promoTitle = 'Showcase your restaurant';
  static const String promoSubtitle = 'Print a QR poster for your tables.';
  static const String getPosterLink = 'Get poster';
  static const String navHome = 'Home';
  static const String navMenu = 'Menu';
  static const String navFeedback = 'Insights';
  static const String navProfile = 'Profile';

  // Phase 2 — QR Code
  static const String qrAppBarTitle = 'QR Code';
  static const String qrEyebrow = 'SHARE YOUR MENU';
  static const String qrTitle = 'Your QR Code';
  static const String qrSubtitle = 'Let guests scan to open your digital menu.';
  static const String qrLinkBadge = 'Menu link';
  static const String qrInfoText = 'Print a copy for each table.';
  static const String downloadQrButton = 'Download QR Code';
  static const String printPosterButton = 'Print Poster';
  static const String shareQrButton = 'Share QR Code';
  static const String menuLinkCopied = 'Menu link copied to clipboard.';
  static const String exportComingSoon =
      'QR poster export will be added in a future update. You can copy and share your menu link now.';

  // Phase 2 — Analytics & Statistics
  static const String statsAppBarTitle = 'Statistics';
  static const String analyticsEyebrow = 'PERFORMANCE';
  static const String analyticsTitle = 'Analytics';
  static const String analyticsSubtitle =
      'See how guests engage with your digital menu.';
  static const String overviewTitle = 'Overview';
  static const String allTimeChip = 'All time';
  static const String linkOpensLabel = 'Link opens';
  static const String menuViewsLabel = 'Menu views';
  static const String feedbackOpensLabel = 'Feedback opens';
  static const String avgRatingLabel = 'Avg rating';
  static const String menuBreakdownTitle = 'Menu Breakdown';
  static const String sectionsLabel = 'Sections';
  static const String categoriesLabel = 'Categories';
  static const String itemsLabel = 'Items';
  static const String activeItemsLabel = 'Active';
  static const String noAnalyticsYet = 'No guest activity recorded yet.';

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
