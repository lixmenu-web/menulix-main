import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/dashboard_viewmodel.dart';
import '../widgets/menulix_bottom_nav_bar.dart';
import '../widgets/menulix_card.dart';
import '../widgets/status_banner.dart';

/// Main Owner Dashboard screen matching `3. Owner Dashboard.pdf`.
class OwnerDashboardView extends GetView<DashboardViewModel> {
  const OwnerDashboardView({super.key});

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
          title: Text(
            AppStrings.appName,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: Icon(
                Icons.settings_outlined,
                color: isDark ? AppColors.creamGold : AppColors.primary,
              ),
              onPressed: () => _showQuickSettingsSheet(context),
            ),
          ],
        ),
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.loadDashboardData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Greeting row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.ownerWorkspaceEyebrow,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.creamGold
                                        : AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppStrings.dashboardWelcomeTitle,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkHeading
                                        : AppColors.heading,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Obx(
                                  () => Text(
                                    "Here's what's happening at ${controller.restaurantName}.",
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? AppColors.darkMuted
                                          : AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.lavenderSoft,
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 28,
                              color: isDark
                                  ? AppColors.deepPurple
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Error banner (if any)
                      Obx(() {
                        final error = controller.errorMessage.value;
                        if (error != null && error.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: StatusBanner(
                              message: error,
                              isError: true,
                              actionLabel: 'Retry',
                              onAction: controller.loadDashboardData,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),

                      // Hero purple gradient card
                      MenulixGradientCard(
                        onTap: controller.goToRestaurantProfile,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  AppStrings.dashboardProfileEyebrow,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 3.5,
                                        backgroundColor: AppColors.white,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        AppStrings.dashboardLiveBadge,
                                        style: TextStyle(
                                          color: AppColors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Obx(() {
                                  final logoUrl =
                                      controller.restaurant.value?.logoUrl;
                                  return CircleAvatar(
                                    radius: 26,
                                    backgroundColor: AppColors.white,
                                    backgroundImage:
                                        (logoUrl != null && logoUrl.isNotEmpty)
                                            ? NetworkImage(logoUrl)
                                            : null,
                                    child: (logoUrl == null || logoUrl.isEmpty)
                                        ? const Icon(
                                            Icons.restaurant_rounded,
                                            color: AppColors.primary,
                                            size: 26,
                                          )
                                        : null,
                                  );
                                }),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Obx(
                                        () => Text(
                                          controller.restaurantName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      const Text(
                                        AppStrings.dashboardPublishedSubtitle,
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppStrings.viewRestaurantProfile,
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.white,
                                  size: 16,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Quick actions
                      Text(
                        AppStrings.quickActionsTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.darkHeading
                              : AppColors.heading,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.article_outlined,
                              label: AppStrings.quickActionTemplates,
                              onTap: () => Get.snackbar(
                                AppStrings.quickActionTemplates,
                                'Templates & customization will be added in Phase 4.',
                                snackPosition: SnackPosition.BOTTOM,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.qr_code_2_rounded,
                              label: AppStrings.quickActionQr,
                              onTap: controller.goToQrCode,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.bar_chart_rounded,
                              label: AppStrings.quickActionInsights,
                              onTap: controller.goToAnalytics,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.visibility_outlined,
                              label: AppStrings.quickActionPreview,
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: controller.publicMenuUrl),
                                );
                                Get.snackbar(
                                  AppStrings.quickActionPreview,
                                  '${AppStrings.menuLinkCopied}\n${controller.publicMenuUrl}',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Promo card (warm cream/orange tint matching design)
                      MenulixCard(
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.creamSoft,
                        borderColor: isDark
                            ? AppColors.darkBorder
                            : AppColors.creamGold.withValues(alpha: 0.7),
                        onTap: controller.goToQrCode,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.promoTitle,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppColors.creamGold
                                          : AppColors.deepPurple,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.promoSubtitle,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.darkBody
                                          : AppColors.body,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        AppStrings.getPosterLink,
                                        style: textTheme.labelLarge?.copyWith(
                                          color: isDark
                                              ? AppColors.creamGold
                                              : AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 16,
                                        color: isDark
                                            ? AppColors.creamGold
                                            : AppColors.primary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.accentOrange.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.inputRadius,
                                ),
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 36,
                                color: AppColors.accentOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Live summary metrics strip (real API data)
                      Obx(() {
                        final stats = controller.statistics.value;
                        return Row(
                          children: [
                            Expanded(
                              child: _MiniStatCard(
                                label: AppStrings.menuViewsLabel,
                                value: '${stats.menuOpens}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniStatCard(
                                label: AppStrings.activeItemsLabel,
                                value: '${stats.activeItemsCount}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniStatCard(
                                label: AppStrings.feedbackOpensLabel,
                                value: '${stats.feedbackCount}',
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Obx(
          () => MenulixBottomNavBar(
            currentIndex: controller.currentTabIndex.value,
            onTap: controller.onBottomNavTap,
            items: const [
              MenulixNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: AppStrings.navHome,
              ),
              MenulixNavItem(
                icon: Icons.article_outlined,
                activeIcon: Icons.article_rounded,
                label: AppStrings.navMenu,
              ),
              MenulixNavItem(
                icon: Icons.bar_chart_outlined,
                activeIcon: Icons.bar_chart_rounded,
                label: AppStrings.navFeedback,
              ),
              MenulixNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: AppStrings.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickSettingsSheet(BuildContext context) {
    Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                leading: const Icon(Icons.storefront_outlined,
                    color: AppColors.primary),
                title: const Text(AppStrings.restaurantRegAppBarTitle),
                onTap: () {
                  Get.back<void>();
                  controller.goToRestaurantProfile();
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.qr_code_2_rounded, color: AppColors.primary),
                title: const Text(AppStrings.qrAppBarTitle),
                onTap: () {
                  Get.back<void>();
                  controller.goToQrCode();
                },
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart_rounded,
                    color: AppColors.primary),
                title: const Text(AppStrings.statsAppBarTitle),
                onTap: () {
                  Get.back<void>();
                  controller.goToAnalytics();
                },
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.logout_rounded, color: AppColors.error),
                title: const Text(
                  AppStrings.logoutButton,
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () {
                  Get.back<void>();
                  controller.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MenulixCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      borderRadius: AppConstants.inputRadius,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lavenderSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.creamGold : AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MenulixCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      borderRadius: AppConstants.inputRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: isDark ? AppColors.darkMuted : AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkHeading : AppColors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
