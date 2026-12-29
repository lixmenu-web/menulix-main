import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../widgets/menulix_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Password reset request screen matching `Forgot Password.pdf`.
class ForgotPasswordView extends GetView<AuthViewModel> {
  const ForgotPasswordView({super.key});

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
            AppStrings.forgotPasswordAppBarTitle,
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

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxFormWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 12),
                          Center(
                            child: Image.asset(
                              isDark ? AppAssets.logoDark : AppAssets.logoLight,
                              height: 108,
                              fit: BoxFit.contain,
                              semanticLabel: AppStrings.appName,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            AppStrings.forgotPasswordTitle,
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
                            AppStrings.forgotPasswordSubtitle,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.darkMuted
                                  : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Obx(
                            () => MenulixTextField(
                              label: AppStrings.emailLabel,
                              controller: controller.forgotEmailController,
                              focusNode: controller.forgotEmailFocus,
                              hintText: AppStrings.emailHint,
                              errorText: controller.forgotEmailError.value,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              autocorrect: false,
                              enableSuggestions: false,
                              onSubmitted: (_) =>
                                  controller.sendPasswordResetFromForgotScreen(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Obx(() {
                            final error = controller.errorMessage.value;
                            if (error != null && error.isNotEmpty) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: StatusBanner(
                                  message: error,
                                  isError: true,
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                          const SizedBox(height: 6),
                          Obx(
                            () => PrimaryButton(
                              label: AppStrings.sendResetLinkButton,
                              isLoading: controller.isLoading.value,
                              onPressed: controller
                                  .sendPasswordResetFromForgotScreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MenulixButton(
                            label: AppStrings.backToSignInButton,
                            variant: MenulixButtonVariant.secondary,
                            onPressed: controller.goToLogin,
                          ),
                        ],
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
}
