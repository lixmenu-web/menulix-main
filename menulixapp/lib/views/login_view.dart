import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../view_models/session_viewmodel.dart';
import '../widgets/brand_header.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Firebase Email/Password & Google Sign-In screen for Restaurant Admins.
class LoginView extends GetView<AuthViewModel> {
  const LoginView({super.key});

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
                              title: AppStrings.loginTitle,
                              subtitle: AppStrings.loginSubtitle,
                            ),
                            const SizedBox(height: 28),
                            _buildCard(context),
                            const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  AppStrings.noAccountPrompt,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                TextButton(
                                  onPressed: controller.goToRegister,
                                  child:
                                      const Text(AppStrings.createAccountLink),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.sessionHint,
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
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
          Text(AppStrings.emailLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.loginEmailController,
              focusNode: controller.loginEmailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => controller.loginPasswordFocus.requestFocus(),
              decoration: InputDecoration(
                hintText: AppStrings.emailHint,
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  size: 20,
                  color: AppColors.muted,
                ),
                errorText: controller.loginEmailError.value,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(AppStrings.passwordLabel, style: labelStyle),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.loginPasswordController,
              focusNode: controller.loginPasswordFocus,
              obscureText: controller.isLoginPasswordObscured.value,
              textInputAction: TextInputAction.done,
              enableSuggestions: false,
              autocorrect: false,
              onSubmitted: (_) => controller.signInWithEmail(),
              decoration: InputDecoration(
                hintText: AppStrings.passwordHint,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
                suffixIcon: IconButton(
                  onPressed: controller.toggleLoginPasswordVisibility,
                  tooltip: controller.isLoginPasswordObscured.value
                      ? AppStrings.showPasswordTooltip
                      : AppStrings.hidePasswordTooltip,
                  icon: Icon(
                    controller.isLoginPasswordObscured.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.body,
                  ),
                ),
                errorText: controller.loginPasswordError.value,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(
              () => TextButton(
                onPressed: controller.isLoading.value
                    ? null
                    : controller.sendPasswordReset,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryHover,
                ),
                child: const Text(AppStrings.forgotPassword),
              ),
            ),
          ),
          Obx(() {
            final error = controller.errorMessage.value;
            final success = controller.successMessage.value;
            final status = controller.authStatus.value;

            if (error != null && error.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: StatusBanner(
                  message: error,
                  isError: true,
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

            if (success != null && success.isNotEmpty) {
              final slug = controller.authorizedRestaurantSlug;
              final title = status == AuthStatus.authorized && slug != null
                  ? '${AppStrings.authenticatedTitle}: $slug'
                  : controller.successTitle.value;
              final showLogout = status == AuthStatus.authorized ||
                  status == AuthStatus.pendingOnboarding;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: StatusBanner(
                  title: title,
                  message: success,
                  actionLabel: showLogout ? AppStrings.logoutButton : null,
                  onAction: showLogout && !controller.isLoading.value
                      ? controller.logout
                      : null,
                ),
              );
            }

            return const SizedBox(height: 8);
          }),
          Obx(
            () => PrimaryButton(
              label: AppStrings.loginButton,
              isLoading: controller.isLoading.value,
              onPressed: controller.signInWithEmail,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  AppStrings.orDivider,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => GoogleSignInButton(
              isLoading: controller.isLoading.value,
              onPressed: controller.signInWithGoogle,
            ),
          ),
        ],
      ),
    );
  }
}
