import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/dashboard_viewmodel.dart';
import '../widgets/menulix_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// QR Code sharing screen matching `5. QR Code.pdf`.
///
/// Uses zero extra packages — displays the restaurant's real public menu URL
/// with a branded QR preview frame and copies the link to clipboard on share.
class QrCodeView extends GetView<DashboardViewModel> {
  const QrCodeView({super.key});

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
            AppStrings.qrAppBarTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxFormWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.qrEyebrow,
                      style: textTheme.labelSmall?.copyWith(
                        color: isDark ? AppColors.creamGold : AppColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.qrTitle,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color:
                            isDark ? AppColors.darkHeading : AppColors.heading,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.qrSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: isDark ? AppColors.darkMuted : AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Framed QR card
                    MenulixCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 24,
                      ),
                      child: Column(
                        children: [
                          Obx(
                            () => Text(
                              controller.restaurantName,
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.creamGold
                                    : AppColors.deepPurple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.creamSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Container(
                              width: 190,
                              height: 190,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.qr_code_2_rounded,
                                size: 156,
                                color: AppColors.deepPurple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.lavenderSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              AppStrings.qrLinkBadge,
                              style: textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.creamGold
                                    : AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Obx(
                            () => SelectableText(
                              controller.publicMenuUrl,
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.darkMuted
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Info banner
                    const StatusBanner(
                      message: AppStrings.qrInfoText,
                      type: StatusBannerType.info,
                    ),
                    const SizedBox(height: 22),

                    // Action buttons matching 5. QR Code.pdf
                    MenulixButton(
                      label: AppStrings.downloadQrButton,
                      icon: Icons.download_rounded,
                      variant: MenulixButtonVariant.primary,
                      onPressed: () {
                        Get.snackbar(
                          AppStrings.downloadQrButton,
                          AppStrings.exportComingSoon,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    MenulixButton(
                      label: AppStrings.printPosterButton,
                      icon: Icons.print_outlined,
                      variant: MenulixButtonVariant.secondary,
                      onPressed: () {
                        Get.snackbar(
                          AppStrings.printPosterButton,
                          AppStrings.exportComingSoon,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    MenulixButton(
                      label: AppStrings.shareQrButton,
                      icon: Icons.ios_share_rounded,
                      variant: MenulixButtonVariant.secondary,
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: controller.publicMenuUrl),
                        );
                        Get.snackbar(
                          AppStrings.shareQrButton,
                          AppStrings.menuLinkCopied,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
