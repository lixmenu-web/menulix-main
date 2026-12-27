import '../localizations/app_strings.dart';
import '../theme/app_constants.dart';

/// Input validators aligned with the Next.js backend Zod rules
/// documented in Technical_Handover_Report.pdf (Sections 2.4 & 3.1).
abstract final class Validators {
  static final RegExp _slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final RegExp _digitsOnlyPattern = RegExp(r'^\d+$');

  /// Normalizes a restaurant slug by trimming whitespace and lowercasing.
  static String normalizeSlug(String value) => value.trim().toLowerCase();

  /// Strips all non-digit characters and caps length to [AppConstants.pinLength].
  static String sanitizePin(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > AppConstants.pinLength) {
      return digits.substring(0, AppConstants.pinLength);
    }
    return digits;
  }

  /// Validates the restaurant slug. Returns null when valid.
  static String? validateSlug(String? rawValue) {
    final slug = normalizeSlug(rawValue ?? '');
    if (slug.isEmpty) {
      return AppStrings.slugRequiredError;
    }
    if (AppConstants.reservedSlugs.contains(slug)) {
      return AppStrings.slugReservedError;
    }
    if (!_slugPattern.hasMatch(slug)) {
      return AppStrings.slugInvalidFormatError;
    }
    return null;
  }

  /// Validates the 4-digit numeric admin PIN. Returns null when valid.
  static String? validatePin(String? rawValue) {
    final pin = rawValue ?? '';
    if (pin.isEmpty) {
      return AppStrings.pinRequiredError;
    }
    if (!_digitsOnlyPattern.hasMatch(pin) ||
        pin.length != AppConstants.pinLength) {
      return AppStrings.pinLengthError;
    }
    return null;
  }
}
