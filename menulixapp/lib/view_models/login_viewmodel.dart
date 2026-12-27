import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/login_request_model.dart';
import '../services/auth_repository.dart';
import '../services/validators.dart';

/// ViewModel for the Restaurant Admin Login screen.
///
/// Manages form state, validation, PIN visibility, and submission flow.
/// Phase 01 performs local validation only — no backend call is executed.
class LoginViewModel extends GetxController {
  LoginViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository;

  // Retained for Phase 02 API integration.
  // ignore: unused_field
  final AuthRepository _authRepository;

  final TextEditingController slugController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final FocusNode slugFocusNode = FocusNode();
  final FocusNode pinFocusNode = FocusNode();

  final RxString slug = ''.obs;
  final RxString pin = ''.obs;
  final RxnString slugError = RxnString();
  final RxnString pinError = RxnString();
  final RxnString statusMessage = RxnString();
  final RxBool isPinObscured = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitted = false.obs;

  /// True when both slug and 4-digit numeric PIN satisfy client validation.
  bool get isFormValid =>
      Validators.validateSlug(slug.value) == null &&
      Validators.validatePin(pin.value) == null;

  void onSlugChanged(String value) {
    final normalized = Validators.normalizeSlug(value);
    slug.value = normalized;
    statusMessage.value = null;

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

  void submitLogin() {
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

    // Build the request model matching POST /api/admin/login so Phase 02
    // can pass it directly to _authRepository.login(request).
    final request = LoginRequestModel(
      slug: normalizedSlug,
      pin: sanitizedPin,
    );

    // Phase 01 intentionally stops before calling the backend API.
    assert(request.slug.isNotEmpty && request.pin.length == 4);
    statusMessage.value = AppStrings.phaseOneNoticeMessage;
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
