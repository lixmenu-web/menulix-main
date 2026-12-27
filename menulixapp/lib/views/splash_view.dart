import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import '../view_models/splash_viewmodel.dart';

/// Menulix Splash Screen.
///
/// Displays the official Menulix logo centered inside a smooth circular
/// progress indicator driven by [SplashViewModel].
class SplashView extends GetView<SplashViewModel> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final ringSize = (screenWidth * 0.56).clamp(180.0, 240.0);
    final logoSize = ringSize - 32;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: ringSize,
                  height: ringSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Only the progress ring rebuilds as progress updates.
                      Obx(
                        () => SizedBox(
                          width: ringSize,
                          height: ringSize,
                          child: CircularProgressIndicator(
                            value: controller.progress.value,
                            strokeWidth: 3.5,
                            strokeCap: StrokeCap.round,
                            backgroundColor: AppColors.splashTrack,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      ClipOval(
                        child: Container(
                          width: logoSize,
                          height: logoSize,
                          color: AppColors.splashBackground,
                          padding: const EdgeInsets.all(14),
                          child: Image.asset(
                            AppAssets.logo,
                            fit: BoxFit.contain,
                            semanticLabel: AppStrings.appName,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  AppStrings.splashLoadingLabel,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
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
