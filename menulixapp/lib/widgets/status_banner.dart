import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_constants.dart';

/// Feedback banner variants matching the approved Menulix UI Kit.
enum StatusBannerType { success, error, info }

/// Reusable semantic status banner for success, error, and information states.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    this.title,
    this.type,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final StatusBannerType? type;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedType =
        type ?? (isError ? StatusBannerType.error : StatusBannerType.info);
    final colors = _resolveColors(resolvedType, isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              colors.icon,
              size: 19,
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.foreground.withValues(alpha: 0.9),
                    height: 1.35,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: colors.foreground,
                      ),
                      child: Text(actionLabel!),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  _BannerColors _resolveColors(StatusBannerType type, bool isDark) {
    switch (type) {
      case StatusBannerType.success:
        return _BannerColors(
          background: isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
          foreground: isDark ? AppColors.darkSuccess : AppColors.success,
          border: isDark
              ? AppColors.darkSuccess.withValues(alpha: 0.35)
              : AppColors.successBorder,
          icon: Icons.check_rounded,
        );
      case StatusBannerType.error:
        return _BannerColors(
          background: isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
          foreground: isDark ? AppColors.darkError : AppColors.error,
          border: isDark
              ? AppColors.darkError.withValues(alpha: 0.35)
              : AppColors.errorBorder,
          icon: Icons.priority_high_rounded,
        );
      case StatusBannerType.info:
        return _BannerColors(
          background: isDark ? AppColors.darkInfoSoft : AppColors.infoSoft,
          foreground: isDark ? AppColors.darkInfo : AppColors.info,
          border: isDark
              ? AppColors.darkInfo.withValues(alpha: 0.35)
              : AppColors.infoBorder,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

class _BannerColors {
  const _BannerColors({
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final IconData icon;
}
