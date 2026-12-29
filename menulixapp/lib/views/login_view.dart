import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../view_models/session_viewmodel.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/menulix_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Firebase Email/Password & Google Sign-In screen for Restaurant Admins.
/// Matches the approved `2. Login.pdf` design reference.
class LoginView extends GetView<AuthViewModel> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding =
                    constraints.maxWidth < 380 ? 20.0 : 28.0;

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
                            // Menulix brand logo
                            Center(
                              child: Image.asset(
                                isDark
                                    ? AppAssets.logoDark
                                    : AppAssets.logoLight,
                                height: 108,
                                fit: BoxFit.contain,
                                semanticLabel: AppStrings.appName,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              AppStrings.loginTitle,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.darkHeading
                                    : AppColors.heading,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.loginSubtitle,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? AppColors.darkMuted
                                    : AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Email field
                            Obx(
                              () => MenulixTextField(
                                label: AppStrings.emailLabel,
                                controller: controller.loginEmailController,
                                focusNode: controller.loginEmailFocus,
                                hintText: AppStrings.emailHint,
                                errorText: controller.loginEmailError.value,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                enableSuggestions: false,
                                onSubmitted: (_) =>
                                    controller.loginPasswordFocus.requestFocus(),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Password field
                            Obx(
                              () => MenulixPasswordField(
                                label: AppStrings.passwordLabel,
                                controller: controller.loginPasswordController,
                                focusNode: controller.loginPasswordFocus,
                                hintText: AppStrings.passwordHint,
                                errorText: controller.loginPasswordError.value,
                                obscureText:
                                    controller.isLoginPasswordObscured.value,
                                onToggleVisibility:
                                    controller.toggleLoginPasswordVisibility,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) =>
                                    controller.signInWithEmail(),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Forgot password link
                            Align(
                              alignment: Alignment.centerRight,
                              child: Obx(
                                () => TextButton(
                                  onPressed: controller.isLoading.value
                                      ? null
                                      : controller.goToForgotPassword,
                                  style: TextButton.styleFrom(
                                    foregroundColor: isDark
                                        ? AppColors.creamGold
                                        : AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 6,
                                    ),
                                  ),
                                  child: const Text(
                                    AppStrings.forgotPassword,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Error / Success / Verification banner
                            _buildStatusBanner(),

                            const SizedBox(height: 8),

                            // Primary Sign In CTA
                            Obx(
                              () => PrimaryButton(
                                label: AppStrings.loginButton,
                                isLoading: controller.isLoading.value,
                                onPressed: controller.signInWithEmail,
                              ),
                            ),
                            const SizedBox(height: 22),

                            // "or continue with" divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.border,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Text(
                                    AppStrings.orDivider,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.darkMuted
                                          : AppColors.muted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.border,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Google Sign-In button
                            Obx(
                              () => GoogleSignInButton(
                                isLoading: controller.isLoading.value,
                                onPressed: controller.signInWithGoogle,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Footer link to Register
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  AppStrings.noAccountPrompt,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? AppColors.darkMuted
                                        : AppColors.muted,
                                  ),
                                ),
                                TextButton(
                                  onPressed: controller.goToRegister,
                                  style: TextButton.styleFrom(
                                    foregroundColor: isDark
                                        ? AppColors.creamGold
                                        : AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                  ),
                                  child: const Text(
                                    AppStrings.createAccountLink,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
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

  Widget _buildStatusBanner() {
    return Obx(() {
      final error = controller.errorMessage.value;
      final success = controller.successMessage.value;
      final status = controller.authStatus.value;

      if (error != null && error.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 10),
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
          padding: const EdgeInsets.only(top: 6, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatusBanner(
                title: title,
                message: success,
                actionLabel: showLogout ? AppStrings.logoutButton : null,
                onAction: showLogout && !controller.isLoading.value
                    ? controller.logout
                    : null,
              ),
              if (status == AuthStatus.authorized) ...[
                const SizedBox(height: 10),
                MenulixButton(
                  label: 'Open Owner Dashboard',
                  variant: MenulixButtonVariant.soft,
                  icon: Icons.dashboard_outlined,
                  onPressed: () => Get.offAllNamed<void>('/dashboard'),
                ),
              ] else if (status == AuthStatus.pendingOnboarding) ...[
                const SizedBox(height: 10),
                MenulixButton(
                  label: AppStrings.restaurantRegAppBarTitle,
                  variant: MenulixButtonVariant.soft,
                  icon: Icons.storefront_outlined,
                  onPressed: () =>
                      Get.toNamed<void>('/restaurant-registration'),
                ),
              ],
            ],
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
