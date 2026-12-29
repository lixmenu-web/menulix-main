import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../services/firebase_auth_client.dart';
import '../services/validators.dart';
import '../views/app_routes.dart';
import 'session_viewmodel.dart';

/// Shared ViewModel for Email/Password Login, Registration, Email Verification,
/// Google Sign-In, and Password Reset.
class AuthViewModel extends GetxController {
  AuthViewModel({
    required AuthRepository authRepository,
    required SessionViewModel sessionViewModel,
  })  : _authRepository = authRepository,
        _sessionViewModel = sessionViewModel;

  final AuthRepository _authRepository;
  final SessionViewModel _sessionViewModel;

  // Login controllers
  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();
  final FocusNode loginEmailFocus = FocusNode();
  final FocusNode loginPasswordFocus = FocusNode();

  // Registration controllers
  final TextEditingController registerNameController = TextEditingController();
  final TextEditingController registerEmailController = TextEditingController();
  final TextEditingController registerPasswordController =
      TextEditingController();
  final TextEditingController registerConfirmPasswordController =
      TextEditingController();
  final FocusNode registerNameFocus = FocusNode();
  final FocusNode registerEmailFocus = FocusNode();
  final FocusNode registerPasswordFocus = FocusNode();
  final FocusNode registerConfirmPasswordFocus = FocusNode();

  // Forgot password controllers
  final TextEditingController forgotEmailController = TextEditingController();
  final FocusNode forgotEmailFocus = FocusNode();

  // Field validation errors
  final RxnString loginEmailError = RxnString();
  final RxnString loginPasswordError = RxnString();
  final RxnString forgotEmailError = RxnString();
  final RxnString registerNameError = RxnString();
  final RxnString registerEmailError = RxnString();
  final RxnString registerPasswordError = RxnString();
  final RxnString registerConfirmPasswordError = RxnString();

  // UI state
  final RxBool isLoginPasswordObscured = true.obs;
  final RxBool isRegisterPasswordObscured = true.obs;
  final RxBool isRegisterConfirmObscured = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool canResendVerification = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString successTitle = RxnString();
  final RxnString successMessage = RxnString();

  Rx<AuthStatus> get authStatus => _sessionViewModel.status;
  String? get authorizedRestaurantSlug =>
      _sessionViewModel.session.value?.restaurantSlug;

  @override
  void onInit() {
    super.onInit();
    _syncSessionBanner();
  }

  void _syncSessionBanner() {
    final currentStatus = _sessionViewModel.status.value;
    if (currentStatus == AuthStatus.authorized) {
      successTitle.value = AppStrings.authenticatedTitle;
      successMessage.value = AppStrings.sessionActiveMessage;
      errorMessage.value = null;
      canResendVerification.value = false;
    } else if (currentStatus == AuthStatus.pendingOnboarding) {
      successTitle.value = AppStrings.pendingOnboardingTitle;
      successMessage.value = AppStrings.pendingOnboardingMessage;
      errorMessage.value = null;
      canResendVerification.value = false;
    } else if (currentStatus == AuthStatus.emailUnverified) {
      errorMessage.value = AppStrings.emailNotVerifiedMessage;
      canResendVerification.value = true;
    } else if (_sessionViewModel.sessionNotice.value != null) {
      errorMessage.value = _sessionViewModel.sessionNotice.value;
    }
  }

  void _clearBanners() {
    errorMessage.value = null;
    successTitle.value = null;
    successMessage.value = null;
    canResendVerification.value = false;
  }

  void toggleLoginPasswordVisibility() {
    isLoginPasswordObscured.value = !isLoginPasswordObscured.value;
  }

  void toggleRegisterPasswordVisibility() {
    isRegisterPasswordObscured.value = !isRegisterPasswordObscured.value;
  }

  void toggleRegisterConfirmVisibility() {
    isRegisterConfirmObscured.value = !isRegisterConfirmObscured.value;
  }

  void goToRegister() {
    _clearBanners();
    Get.toNamed<void>(AppRoutes.register);
  }

  void goToLogin() {
    _clearBanners();
    Get.offNamed<void>(AppRoutes.login);
  }

  void goToForgotPassword() {
    _clearBanners();
    forgotEmailError.value = null;
    if (forgotEmailController.text.isEmpty &&
        loginEmailController.text.isNotEmpty) {
      forgotEmailController.text = loginEmailController.text.trim();
    }
    Get.toNamed<void>(AppRoutes.forgotPassword);
  }

  void goToCheckYourEmail() {
    Get.toNamed<void>(AppRoutes.checkYourEmail);
  }

  Future<void> signInWithEmail() async {
    if (isLoading.value) return;

    final email = Validators.normalizeEmail(loginEmailController.text);
    final password = loginPasswordController.text;

    loginEmailError.value = Validators.validateEmail(email);
    loginPasswordError.value = password.isEmpty
        ? AppStrings.passwordRequiredError
        : null;

    if (loginEmailError.value != null || loginPasswordError.value != null) {
      return;
    }

    _clearBanners();
    isLoading.value = true;

    try {
      final user = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );

      if (!user.emailVerified) {
        _sessionViewModel.setEmailUnverified(user);
        canResendVerification.value = true;
        errorMessage.value = AppStrings.emailNotVerifiedMessage;
        return;
      }

      await _authorizeWithBackend(user);
      loginPasswordController.clear();
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerWithEmail() async {
    if (isLoading.value) return;

    final fullName = registerNameController.text.trim();
    final email = Validators.normalizeEmail(registerEmailController.text);
    final password = registerPasswordController.text;
    final confirmPassword = registerConfirmPasswordController.text;

    registerNameError.value = Validators.validateName(fullName);
    registerEmailError.value = Validators.validateEmail(email);
    registerPasswordError.value = Validators.validatePassword(password);
    registerConfirmPasswordError.value =
        Validators.validateConfirmPassword(password, confirmPassword);

    if (registerNameError.value != null ||
        registerEmailError.value != null ||
        registerPasswordError.value != null ||
        registerConfirmPasswordError.value != null) {
      return;
    }

    _clearBanners();
    isLoading.value = true;

    try {
      final user = await _authRepository.registerWithEmail(
        fullName: fullName,
        email: email,
        password: password,
      );

      _sessionViewModel.setEmailUnverified(user);
      canResendVerification.value = true;
      successTitle.value = AppStrings.verifyEmailTitle;
      successMessage.value = AppStrings.verifyEmailSentMessage;
      registerPasswordController.clear();
      registerConfirmPasswordController.clear();
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    if (isLoading.value) return;

    _clearBanners();
    isLoading.value = true;

    try {
      final user = await _authRepository.signInWithGoogle();
      if (!user.emailVerified) {
        _sessionViewModel.setEmailUnverified(user);
        canResendVerification.value = true;
        errorMessage.value = AppStrings.emailNotVerifiedMessage;
        return;
      }

      await _authorizeWithBackend(user);
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.googleSignInFailedError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset() async {
    if (isLoading.value) return;

    final email = Validators.normalizeEmail(loginEmailController.text);
    final emailValidation = Validators.validateEmail(email);
    loginEmailError.value = emailValidation;
    if (emailValidation != null) return;

    _clearBanners();
    isLoading.value = true;

    try {
      await _authRepository.sendPasswordResetEmail(email);
      successTitle.value = AppStrings.passwordResetTitle;
      successMessage.value = AppStrings.passwordResetSentMessage;
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordResetFromForgotScreen() async {
    if (isLoading.value) return;

    final email = Validators.normalizeEmail(forgotEmailController.text);
    final emailValidation = Validators.validateEmail(email);
    forgotEmailError.value = emailValidation;
    if (emailValidation != null) return;

    _clearBanners();
    isLoading.value = true;

    try {
      await _authRepository.sendPasswordResetEmail(email);
      loginEmailController.text = email;
      successTitle.value = AppStrings.passwordResetTitle;
      successMessage.value = AppStrings.passwordResetSentMessage;
      goToCheckYourEmail();
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendVerificationEmail() async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      await _authRepository.sendEmailVerification();
      errorMessage.value = null;
      successTitle.value = AppStrings.verifyEmailTitle;
      successMessage.value = AppStrings.verificationResentMessage;
      canResendVerification.value = true;
    } on AuthFailure catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _authorizeWithBackend(dynamic user) async {
    try {
      final verified = await _authRepository.verifyBackendAuthorization(
        forceRefreshToken: true,
      );
      _sessionViewModel.setAuthorizedSession(
        user: user,
        verifiedSession: verified,
      );
      successTitle.value = AppStrings.authenticatedTitle;
      successMessage.value = AppStrings.sessionActiveMessage;
    } on ApiException catch (e) {
      if (e.errorCode == 'EMAIL_NOT_VERIFIED') {
        _sessionViewModel.setEmailUnverified(user);
        canResendVerification.value = true;
        errorMessage.value = AppStrings.emailNotVerifiedMessage;
        return;
      }
      if (e.errorCode == 'ADMIN_NOT_AUTHORIZED' ||
          e.errorCode == 'SESSION_RESTAURANT_MISMATCH') {
        _sessionViewModel.setPendingOnboarding(user);
        successTitle.value = AppStrings.pendingOnboardingTitle;
        successMessage.value = AppStrings.pendingOnboardingMessage;
        return;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _sessionViewModel.logout();
      _clearBanners();
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    loginEmailFocus.dispose();
    loginPasswordFocus.dispose();
    forgotEmailController.dispose();
    forgotEmailFocus.dispose();
    registerNameController.dispose();
    registerEmailController.dispose();
    registerPasswordController.dispose();
    registerConfirmPasswordController.dispose();
    registerNameFocus.dispose();
    registerEmailFocus.dispose();
    registerPasswordFocus.dispose();
    registerConfirmPasswordFocus.dispose();
    super.onClose();
  }
}
