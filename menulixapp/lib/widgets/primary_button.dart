import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_constants.dart';

/// Button variants defined in the approved Menulix UI Kit.
enum MenulixButtonVariant {
  /// Solid Medium Purple (`#6B21A8`) with white label.
  primary,

  /// White/Surface outlined button with purple label.
  secondary,

  /// Solid Accent Orange (`#F59651`) with dark label.
  accent,

  /// Soft lavender (`#F3ECF8`) fill with purple label.
  soft,
}

/// Reusable button component supporting all 4 Menulix UI Kit variants.
class MenulixButton extends StatelessWidget {
  const MenulixButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MenulixButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.height = AppConstants.buttonHeight,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final MenulixButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double height;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _resolveColors(variant, isDark);

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(palette.foreground),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 19, color: palette.foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: palette.foreground,
                  ),
                ),
              ),
            ],
          );

    final button = Material(
      color: onPressed == null || isLoading
          ? palette.background.withValues(alpha: 0.65)
          : palette.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        side: palette.borderColor != null
            ? BorderSide(color: palette.borderColor!)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        onTap: isLoading ? null : onPressed,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  _ButtonPalette _resolveColors(MenulixButtonVariant variant, bool isDark) {
    switch (variant) {
      case MenulixButtonVariant.primary:
        return const _ButtonPalette(
          background: AppColors.mediumPurple,
          foreground: AppColors.white,
        );
      case MenulixButtonVariant.secondary:
        return _ButtonPalette(
          background: isDark ? AppColors.darkSurface : AppColors.white,
          foreground: isDark ? AppColors.darkHeading : AppColors.mediumPurple,
          borderColor:
              isDark ? AppColors.darkBorderStrong : AppColors.borderStrong,
        );
      case MenulixButtonVariant.accent:
        return const _ButtonPalette(
          background: AppColors.accentOrange,
          foreground: AppColors.heading,
        );
      case MenulixButtonVariant.soft:
        return _ButtonPalette(
          background:
              isDark ? AppColors.darkSurfaceElevated : AppColors.lavenderSoft,
          foreground: isDark ? AppColors.creamGold : AppColors.mediumPurple,
        );
    }
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final Color background;
  final Color foreground;
  final Color? borderColor;
}

/// Primary button alias preserving compatibility with existing auth views.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MenulixButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      variant: MenulixButtonVariant.primary,
    );
  }
}
