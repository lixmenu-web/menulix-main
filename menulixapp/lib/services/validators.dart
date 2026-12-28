import '../localizations/app_strings.dart';
import '../theme/app_constants.dart';

/// Input validators for Firebase Email/Password authentication.
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String? validateName(String? rawValue) {
    final name = (rawValue ?? '').trim();
    if (name.isEmpty) {
      return AppStrings.nameRequiredError;
    }
    if (name.length < 2) {
      return AppStrings.nameTooShortError;
    }
    return null;
  }

  static String? validateEmail(String? rawValue) {
    final email = normalizeEmail(rawValue ?? '');
    if (email.isEmpty) {
      return AppStrings.emailRequiredError;
    }
    if (!_emailPattern.hasMatch(email)) {
      return AppStrings.emailInvalidError;
    }
    return null;
  }

  static String? validatePassword(String? rawValue) {
    final password = rawValue ?? '';
    if (password.isEmpty) {
      return AppStrings.passwordRequiredError;
    }
    if (password.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordTooShortError;
    }
    return null;
  }

  static String? validateConfirmPassword(String? password, String? confirm) {
    final value = confirm ?? '';
    if (value.isEmpty) {
      return AppStrings.confirmPasswordRequiredError;
    }
    if (value != (password ?? '')) {
      return AppStrings.passwordsDoNotMatchError;
    }
    return null;
  }
}
