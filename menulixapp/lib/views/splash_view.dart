import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../view_models/splash_viewmodel.dart';

/// Menulix Splash Screen matching the approved design reference.
///
/// Displays the Menulix logo centered inside a circular progress ring driven
/// by [SplashViewModel], over a soft lavender vertical gradient background.
class SplashView extends GetView<SplashViewModel> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final ringSize = (screenWidth * 0.62).clamp(200.0, 250.0);
    final innerSize = ringSize - 22;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? const [
                      AppColors.darkBackground,
                      AppColors.darkSurface,
                    ]
                  : const [
                      AppColors.white,
                      AppColors.background,
                      AppColors.lavenderSoft,
                    ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: ringSize,
                        height: ringSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer subtle card circle shadow
                            Container(
                              width: ringSize,
                              height: ringSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.deepPurple
                                        .withValues(alpha: isDark ? 0.35 : 0.06),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                            ),
                            // Inner logo circle
                            ClipOval(
                              child: Container(
                                width: innerSize,
                                height: innerSize,
                                color: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.white,
                                padding: const EdgeInsets.all(24),
                                child: Image.asset(
                                  AppAssets.logo,
                                  fit: BoxFit.contain,
                                  semanticLabel: AppStrings.appName,
                                ),
                              ),
                            ),
                            // Progress ring (only this rebuilds on tick)
                            Obx(
                              () => SizedBox(
                                width: ringSize - 8,
                                height: ringSize - 8,
                                child: CircularProgressIndicator(
                                  value: controller.progress.value,
                                  strokeWidth: 4,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.splashTrack,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          AppStrings.splashTagline,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: isDark
                                ? AppColors.darkHeading
                                : AppColors.deepPurple,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.autorenew_rounded,
                        size: 20,
                        color: isDark
                            ? AppColors.creamGold
                            : AppColors.primary.withValues(alpha: 0.75),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.splashLoadingLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkMuted : AppColors.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
