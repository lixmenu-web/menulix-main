import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';

/// Secure 4-digit numeric PIN input field with visual digit indicator boxes.
class PinInputField extends StatelessWidget {
  const PinInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.pinValue,
    required this.obscureText,
    required this.onChanged,
    required this.onToggleVisibility,
    this.onSubmitted,
    this.errorText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String pinValue;
  final bool obscureText;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleVisibility;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.pinLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.heading,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            IconButton(
              onPressed: onToggleVisibility,
              tooltip: obscureText
                  ? AppStrings.showPinTooltip
                  : AppStrings.hidePinTooltip,
              visualDensity: VisualDensity.compact,
              iconSize: 20,
              color: AppColors.body,
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          obscureText: obscureText,
          obscuringCharacter: '●',
          maxLength: AppConstants.pinLength,
          enableSuggestions: false,
          autocorrect: false,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.heading,
            letterSpacing: 10,
          ),
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(AppConstants.pinLength),
          ],
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            counterText: '',
            hintText: AppStrings.pinHint,
            hintStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              size: 20,
              color: AppColors.muted,
            ),
            errorText: hasError ? errorText : null,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(AppConstants.pinLength, (index) {
            final isFilled = index < pinValue.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasError
                    ? AppColors.error
                    : isFilled
                        ? AppColors.primary
                        : AppColors.border,
              ),
            );
          }),
        ),
      ],
    );
  }
}
