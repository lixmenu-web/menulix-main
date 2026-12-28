import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/login_viewmodel.dart';
import '../widgets/brand_header.dart';
import '../widgets/pin_input_field.dart';
import '../widgets/primary_button.dart';

/// Restaurant Admin Login Screen.
///
/// Collects the Restaurant Slug and a 4-digit numeric PIN.
/// All validation and state logic live inside [LoginViewModel].
class LoginView extends GetView<LoginViewModel> {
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
                            const BrandHeader(),
                            const SizedBox(height: 28),
                            _buildLoginCard(context),
                            const SizedBox(height: 20),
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

  Widget _buildLoginCard(BuildContext context) {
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
          Text(
            AppStrings.restaurantSlugLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.heading,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => TextField(
              controller: controller.slugController,
              focusNode: controller.slugFocusNode,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              onChanged: controller.onSlugChanged,
              onSubmitted: (_) => controller.pinFocusNode.requestFocus(),
              decoration: InputDecoration(
                hintText: AppStrings.restaurantSlugHint,
                helperText: AppStrings.restaurantSlugHelper,
                prefixIcon: const Icon(
                  Icons.storefront_outlined,
                  size: 20,
                  color: AppColors.muted,
                ),
                errorText: controller.slugError.value,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Obx(
            () => PinInputField(
              controller: controller.pinController,
              focusNode: controller.pinFocusNode,
              pinValue: controller.pin.value,
              obscureText: controller.isPinObscured.value,
              errorText: controller.pinError.value,
              onChanged: controller.onPinChanged,
              onToggleVisibility: controller.togglePinVisibility,
              onSubmitted: (_) {
                if (controller.isFormValid) {
                  controller.submitLogin();
                }
              },
            ),
          ),
          Obx(() {
            final error = controller.errorMessage.value;
            final message = controller.statusMessage.value;
            final isAuthed = controller.isAuthenticated.value;

            if (error != null && error.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius:
                        BorderRadius.circular(AppConstants.inputRadius),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          error,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.error,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (message == null || message.isEmpty) {
              return const SizedBox(height: 22);
            }

            return Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.infoSoft,
                  borderRadius: BorderRadius.circular(AppConstants.inputRadius),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAuthed && controller.authenticatedSlug != null
                                ? '${AppStrings.authenticatedTitle}: ${controller.authenticatedSlug}'
                                : AppStrings.authenticatedTitle,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.info,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.body,
                              height: 1.35,
                            ),
                          ),
                          if (isAuthed) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.logout,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: AppColors.info,
                                ),
                                child: const Text(AppStrings.logoutButton),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          Obx(
            () => PrimaryButton(
              label: AppStrings.loginButton,
              isLoading: controller.isLoading.value,
              onPressed: controller.isFormValid ? controller.submitLogin : null,
            ),
          ),
        ],
      ),
    );
  }
}
