import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../widgets/menulix_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Firebase Email/Password Registration screen for Restaurant Admins.
/// Matches the approved `3. Register.pdf` design reference while preserving
/// existing confirm-password validation and Firebase Auth integration.
class RegisterView extends GetView<AuthViewModel> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(
              Icons.chevron_left_rounded,
              size: 30,
              color: isDark ? AppColors.creamGold : AppColors.primary,
            ),
            onPressed: () => Get.back<void>(),
          ),
          title: Text(
            AppStrings.registerAppBarTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
        ),
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding =
                    constraints.maxWidth < 380 ? 20.0 : 28.0;

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 16,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppConstants.maxFormWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  AppStrings.registerStepEyebrow,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.creamGold
                                        : AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.registerTitle,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkHeading
                                        : AppColors.heading,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.registerSubtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? AppColors.darkMuted
                                        : AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 28),

                                // Full name
                                Obx(
                                  () => MenulixTextField(
                                    label: AppStrings.fullNameLabel,
                                    controller:
                                        controller.registerNameController,
                                    focusNode: controller.registerNameFocus,
                                    hintText: AppStrings.fullNameHint,
                                    errorText:
                                        controller.registerNameError.value,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) => controller
                                        .registerEmailFocus
                                        .requestFocus(),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Email
                                Obx(
                                  () => MenulixTextField(
                                    label: AppStrings.emailLabel,
                                    controller:
                                        controller.registerEmailController,
                                    focusNode: controller.registerEmailFocus,
                                    hintText: AppStrings.emailHint,
                                    errorText:
                                        controller.registerEmailError.value,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    onSubmitted: (_) => controller
                                        .registerPasswordFocus
                                        .requestFocus(),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Password
                                Obx(
                                  () => MenulixPasswordField(
                                    label: AppStrings.passwordLabel,
                                    controller:
                                        controller.registerPasswordController,
                                    focusNode: controller.registerPasswordFocus,
                                    hintText: AppStrings.choosePasswordHint,
                                    helperText:
                                        AppStrings.registerPasswordHelper,
                                    errorText:
                                        controller.registerPasswordError.value,
                                    obscureText: controller
                                        .isRegisterPasswordObscured.value,
                                    onToggleVisibility: controller
                                        .toggleRegisterPasswordVisibility,
                                    textInputAction: TextInputAction.next,
                                    onSubmitted: (_) => controller
                                        .registerConfirmPasswordFocus
                                        .requestFocus(),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Confirm password (preserves existing validation)
                                Obx(
                                  () => MenulixPasswordField(
                                    label: AppStrings.confirmPasswordLabel,
                                    controller: controller
                                        .registerConfirmPasswordController,
                                    focusNode:
                                        controller.registerConfirmPasswordFocus,
                                    hintText: AppStrings.confirmPasswordHint,
                                    errorText: controller
                                        .registerConfirmPasswordError.value,
                                    obscureText: controller
                                        .isRegisterConfirmObscured.value,
                                    onToggleVisibility: controller
                                        .toggleRegisterConfirmVisibility,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) =>
                                        controller.registerWithEmail(),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Status banners
                                Obx(() {
                                  final error = controller.errorMessage.value;
                                  final success =
                                      controller.successMessage.value;

                                  if (error != null && error.isNotEmpty) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: StatusBanner(
                                        message: error,
                                        isError: true,
                                      ),
                                    );
                                  }

                                  if (success != null && success.isNotEmpty) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: StatusBanner(
                                        title: controller.successTitle.value,
                                        message: success,
                                        actionLabel: controller
                                                .canResendVerification.value
                                            ? AppStrings.resendVerification
                                            : null,
                                        onAction: controller
                                                    .canResendVerification
                                                    .value &&
                                                !controller.isLoading.value
                                            ? controller
                                                .resendVerificationEmail
                                            : null,
                                      ),
                                    );
                                  }

                                  return const SizedBox.shrink();
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Pinned bottom CTA matching 3. Register.pdf
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        10,
                        horizontalPadding,
                        20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppConstants.maxFormWidth,
                          ),
                          child: Obx(
                            () => PrimaryButton(
                              label: AppStrings.registerButton,
                              isLoading: controller.isLoading.value,
                              onPressed: controller.registerWithEmail,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
