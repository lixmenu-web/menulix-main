import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/auth_viewmodel.dart';
import '../widgets/primary_button.dart';

/// Password recovery confirmation screen matching `Check Your Email.pdf`.
///
/// Note: Firebase resets passwords through the emailed recovery link rather
/// than an in-app password input without an `oobCode`, so this screen shows
/// clear recovery guidance and a return action instead of an inactive field.
class CheckYourEmailView extends GetView<AuthViewModel> {
  const CheckYourEmailView({super.key});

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
            AppStrings.checkEmailAppBarTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
        ),
        body: SafeArea(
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
                        const SizedBox(height: 26),
                        Text(
                          AppStrings.checkEmailEyebrow,
                          style: textTheme.labelSmall?.copyWith(
                            color:
                                isDark ? AppColors.creamGold : AppColors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.checkEmailTitle,
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkHeading
                                : AppColors.heading,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.checkEmailSubtitle,
                          style: textTheme.bodyMedium?.copyWith(
                            color:
                                isDark ? AppColors.darkMuted : AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.lavenderSoft,
                            borderRadius: BorderRadius.circular(
                              AppConstants.cardRadius,
                            ),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lavenderContainer,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.didNotGetEmailTitle,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.darkHeading
                                      : AppColors.deepPurple,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.didNotGetEmailBody,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: isDark
                                      ? AppColors.darkBody
                                      : AppColors.body,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        PrimaryButton(
                          label: AppStrings.backToSignInButton,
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
    );
  }
}
