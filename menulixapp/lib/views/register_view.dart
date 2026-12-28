import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../widgets/brand_header.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Firebase Email/Password Registration screen for Restaurant Admins.
class RegisterView extends GetView<AuthViewModel> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding =
                    constraints.maxWidth < 380 ? 16.0 : 24.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 56,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppConstants.maxFormWidth,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const BrandHeader(
                              title: AppStrings.registerTitle,
                              subtitle: AppStrings.registerSubtitle,
                            ),
                            const SizedBox(height: 28),
                            _buildCard(context),
                            const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  AppStrings.haveAccountPrompt,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                TextButton(
                                  onPressed: controller.goToLogin,
                                  child: const Text(AppStrings.signInLink),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.heading,
          fontWeight: FontWeight.w600,
        );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.fullNameLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.registerNameController,
              focusNode: controller.registerNameFocus,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => controller.registerEmailFocus.requestFocus(),
              decoration: InputDecoration(
                hintText: AppStrings.fullNameHint,
                prefixIcon: const Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
                errorText: controller.registerNameError.value,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.emailLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.registerEmailController,
              focusNode: controller.registerEmailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) =>
                  controller.registerPasswordFocus.requestFocus(),
              decoration: InputDecoration(
                hintText: AppStrings.emailHint,
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  size: 20,
                  color: AppColors.muted,
                ),
                errorText: controller.registerEmailError.value,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.passwordLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.registerPasswordController,
              focusNode: controller.registerPasswordFocus,
              obscureText: controller.isRegisterPasswordObscured.value,
              textInputAction: TextInputAction.next,
              enableSuggestions: false,
              autocorrect: false,
              onSubmitted: (_) =>
                  controller.registerConfirmPasswordFocus.requestFocus(),
              decoration: InputDecoration(
                hintText: AppStrings.passwordHint,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
                suffixIcon: IconButton(
                  onPressed: controller.toggleRegisterPasswordVisibility,
                  tooltip: controller.isRegisterPasswordObscured.value
                      ? AppStrings.showPasswordTooltip
                      : AppStrings.hidePasswordTooltip,
                  icon: Icon(
                    controller.isRegisterPasswordObscured.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.body,
                  ),
                ),
                errorText: controller.registerPasswordError.value,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.confirmPasswordLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.registerConfirmPasswordController,
              focusNode: controller.registerConfirmPasswordFocus,
              obscureText: controller.isRegisterConfirmObscured.value,
              textInputAction: TextInputAction.done,
              enableSuggestions: false,
              autocorrect: false,
              onSubmitted: (_) => controller.registerWithEmail(),
              decoration: InputDecoration(
                hintText: AppStrings.confirmPasswordHint,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
                suffixIcon: IconButton(
                  onPressed: controller.toggleRegisterConfirmVisibility,
                  tooltip: controller.isRegisterConfirmObscured.value
                      ? AppStrings.showPasswordTooltip
                      : AppStrings.hidePasswordTooltip,
                  icon: Icon(
                    controller.isRegisterConfirmObscured.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.body,
                  ),
                ),
                errorText: controller.registerConfirmPasswordError.value,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final error = controller.errorMessage.value;
            final success = controller.successMessage.value;

            if (error != null && error.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: StatusBanner(
                  message: error,
                  isError: true,
                ),
              );
            }

            if (success != null && success.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: StatusBanner(
                  title: controller.successTitle.value,
                  message: success,
                  actionLabel: controller.canResendVerification.value
                      ? AppStrings.resendVerification
                      : null,
                  onAction: controller.canResendVerification.value &&
                          !controller.isLoading.value
                      ? controller.resendVerificationEmail
                      : null,
                ),
              );
            }

            return const SizedBox(height: 6);
          }),
          Obx(
            () => PrimaryButton(
              label: AppStrings.registerButton,
              isLoading: controller.isLoading.value,
              onPressed: controller.registerWithEmail,
            ),
          ),
        ],
      ),
    );
  }
}
