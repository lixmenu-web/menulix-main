import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/dashboard_viewmodel.dart';
import '../widgets/menulix_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_banner.dart';

/// Restaurant onboarding & profile screen matching `4 . Restaurant Registration.pdf`.
///
/// Saves supported fields (`nameEn`, `phoneNumber`) through the existing
/// `PUT /api/admin/settings` endpoint for authorized admins.
/// Cuisine type and location are UI-only placeholders until backend support exists.
class RestaurantRegistrationView extends GetView<DashboardViewModel> {
  const RestaurantRegistrationView({super.key});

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
            AppStrings.restaurantRegAppBarTitle,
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
                          vertical: 14,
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
                                  AppStrings.restaurantRegStepEyebrow,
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
                                  AppStrings.restaurantRegTitle,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkHeading
                                        : AppColors.heading,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.restaurantRegSubtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? AppColors.darkMuted
                                        : AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Pending onboarding notice if not yet linked to a restaurant
                                Obx(() {
                                  if (controller.isPendingOnboarding) {
                                    return const Padding(
                                      padding: EdgeInsets.only(bottom: 18),
                                      child: StatusBanner(
                                        title:
                                            AppStrings.pendingOnboardingTitle,
                                        message: AppStrings
                                            .restaurantRegPendingNotice,
                                        type: StatusBannerType.info,
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }),

                                // Upload restaurant logo banner
                                Material(
                                  color: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.lavenderSoft,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.inputRadius,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.inputRadius,
                                    ),
                                    onTap: () {
                                      Get.snackbar(
                                        AppStrings.uploadLogoTitle,
                                        'Logo upload via R2 will be connected in Phase 4.',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.photo_camera_outlined,
                                            size: 24,
                                            color: isDark
                                                ? AppColors.creamGold
                                                : AppColors.primary,
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  AppStrings.uploadLogoTitle,
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: isDark
                                                        ? AppColors.creamGold
                                                        : AppColors.primary,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  AppStrings.uploadLogoSubtitle,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: isDark
                                                        ? AppColors.darkMuted
                                                        : AppColors.muted,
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
                                const SizedBox(height: 20),

                                // Restaurant name (persisted via PUT /api/admin/settings -> nameEn)
                                Obx(
                                  () => MenulixTextField(
                                    label: AppStrings.restaurantNameLabel,
                                    controller:
                                        controller.restaurantNameController,
                                    hintText: AppStrings.restaurantNameHint,
                                    errorText:
                                        controller.restaurantNameError.value,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Cuisine type (UI field — no backend column yet)
                                Obx(
                                  () => MenulixDropdownField<String>(
                                    label: AppStrings.cuisineTypeLabel,
                                    hintText: AppStrings.cuisineTypeHint,
                                    value: controller.selectedCuisine.value,
                                    items: DashboardViewModel.cuisineOptions
                                        .map(
                                          (cuisine) => DropdownMenuItem(
                                            value: cuisine,
                                            child: Text(cuisine),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) =>
                                        controller.selectedCuisine.value =
                                            value,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Contact phone (persisted via PUT /api/admin/settings -> phoneNumber)
                                MenulixTextField(
                                  label: AppStrings.contactPhoneLabel,
                                  controller:
                                      controller.contactPhoneController,
                                  hintText: AppStrings.contactPhoneHint,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.done,
                                ),
                                const SizedBox(height: 18),

                                // Location (UI field — no backend column yet)
                                Obx(
                                  () => MenulixDropdownField<String>(
                                    label: AppStrings.locationLabel,
                                    hintText: AppStrings.locationHint,
                                    value: controller.selectedLocation.value,
                                    items: DashboardViewModel.locationOptions
                                        .map(
                                          (loc) => DropdownMenuItem(
                                            value: loc,
                                            child: Text(loc),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) =>
                                        controller.selectedLocation.value =
                                            value,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Info banner
                                const StatusBanner(
                                  message: AppStrings.restaurantRegInfo,
                                  type: StatusBannerType.info,
                                ),
                                const SizedBox(height: 14),

                                // Error / success feedback
                                Obx(() {
                                  final error = controller.errorMessage.value;
                                  final success =
                                      controller.successMessage.value;
                                  if (error != null && error.isNotEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: StatusBanner(
                                        message: error,
                                        isError: true,
                                      ),
                                    );
                                  }
                                  if (success != null && success.isNotEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: StatusBanner(
                                        message: success,
                                        type: StatusBannerType.success,
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Pinned bottom CTA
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
                              label: AppStrings.saveAndContinueButton,
                              isLoading: controller.isSaving.value,
                              onPressed: controller.saveRestaurantProfile,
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
