import 'package:flutter/material.dart';

import '../localizations/app_strings.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';

/// Reusable Menulix branding header shown at the top of auth screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    this.title = AppStrings.loginTitle,
    this.subtitle = AppStrings.loginSubtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.splashBackground,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              AppAssets.logo,
              fit: BoxFit.contain,
              semanticLabel: AppStrings.appName,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
