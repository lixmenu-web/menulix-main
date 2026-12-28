import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/login_request_model.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../services/validators.dart';
import 'session_viewmodel.dart';

/// ViewModel for the Restaurant Admin Login screen.
///
/// Manages form state, validation, backend login, session verification,
/// and logout actions while keeping all UI rendering inside LoginView.
class LoginViewModel extends GetxController {
  LoginViewModel({
    required AuthRepository authRepository,
    required SessionViewModel sessionViewModel,
  })  : _authRepository = authRepository,
        _sessionViewModel = sessionViewModel;

  final AuthRepository _authRepository;
  final SessionViewModel _sessionViewModel;

  final TextEditingController slugController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final FocusNode slugFocusNode = FocusNode();
  final FocusNode pinFocusNode = FocusNode();

  final RxString slug = ''.obs;
  final RxString pin = ''.obs;
  final RxnString slugError = RxnString();
  final RxnString pinError = RxnString();
  final RxnString errorMessage = RxnString();
  final RxnString statusMessage = RxnString();
  final RxBool isPinObscured = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitted = false.obs;

  RxBool get isAuthenticated => _sessionViewModel.isAuthenticated;

  String? get authenticatedSlug =>
      _sessionViewModel.session.value?.restaurantSlug;

  /// True when both slug and 4-digit numeric PIN satisfy client validation.
  bool get isFormValid =>
      Validators.validateSlug(slug.value) == null &&
      Validators.validatePin(pin.value) == null;

  @override
  void onInit() {
    super.onInit();
    final notice = _sessionViewModel.sessionNotice.value;
    if (notice != null && notice.isNotEmpty) {
      errorMessage.value = notice;
    }
    if (_sessionViewModel.isAuthenticated.value) {
      statusMessage.value = AppStrings.sessionActiveMessage;
    }
  }

  void onSlugChanged(String value) {
    final normalized = Validators.normalizeSlug(value);
    slug.value = normalized;
    statusMessage.value = null;
    errorMessage.value = null;

    if (isSubmitted.value) {
      slugError.value = Validators.validateSlug(normalized);
    } else if (slugError.value != null &&
        Validators.validateSlug(normalized) == null) {
      slugError.value = null;
    }
  }

  void onPinChanged(String value) {
    final sanitized = Validators.sanitizePin(value);
    if (sanitized != value) {
      pinController.value = TextEditingValue(
        text: sanitized,
        selection: TextSelection.collapsed(offset: sanitized.length),
      );
    }

    pin.value = sanitized;
    statusMessage.value = null;
    errorMessage.value = null;

    if (isSubmitted.value) {
      pinError.value = Validators.validatePin(sanitized);
    } else if (pinError.value != null &&
        Validators.validatePin(sanitized) == null) {
      pinError.value = null;
    }
  }

  void togglePinVisibility() {
    isPinObscured.value = !isPinObscured.value;
  }

  Future<void> submitLogin() async {
    if (isLoading.value) return;

    isSubmitted.value = true;
    final normalizedSlug = Validators.normalizeSlug(slugController.text);
    final sanitizedPin = Validators.sanitizePin(pinController.text);

    slug.value = normalizedSlug;
    pin.value = sanitizedPin;

    final slugValidationError = Validators.validateSlug(normalizedSlug);
    final pinValidationError = Validators.validatePin(sanitizedPin);

    slugError.value = slugValidationError;
    pinError.value = pinValidationError;

    if (slugValidationError != null || pinValidationError != null) {
      statusMessage.value = null;
      return;
    }

    errorMessage.value = null;
    statusMessage.value = null;
    isLoading.value = true;

    try {
      final request = LoginRequestModel(
        slug: normalizedSlug,
        pin: sanitizedPin,
      );

      final loginResponse = await _authRepository.login(request);

      // Verify the persisted cookie session against the backend.
      final verifiedSession = await _authRepository.checkSession();
      if (verifiedSession == null) {
        await _authRepository.clearLocalSession();
        errorMessage.value = AppStrings.sessionExpiredMessage;
        return;
      }

      if (verifiedSession.restaurantSlug != normalizedSlug ||
          verifiedSession.restaurantId != loginResponse.restaurantId) {
        await _authRepository.clearLocalSession();
        errorMessage.value = AppStrings.sessionMismatchError;
        return;
      }

      _sessionViewModel.setVerifiedSession(verifiedSession);
      pinController.clear();
      pin.value = '';
      isSubmitted.value = false;
      statusMessage.value = AppStrings.sessionActiveMessage;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = AppStrings.serverError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _sessionViewModel.logout();
      statusMessage.value = null;
      errorMessage.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    slugController.dispose();
    pinController.dispose();
    slugFocusNode.dispose();
    pinFocusNode.dispose();
    super.onClose();
  }
}
