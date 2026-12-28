import 'package:flutter/material.dart';

import '../theme/app_constants.dart';

/// Reusable modal dialog shell matching the approved Menulix UI Kit dialogs.
class MenulixDialog extends StatelessWidget {
  const MenulixDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.dialogRadius),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spaceXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: textTheme.headlineSmall),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: textTheme.bodyMedium),
              ],
              const SizedBox(height: AppConstants.spaceLg),
              content,
              if (actions != null) ...[
                const SizedBox(height: AppConstants.spaceXl),
                actions!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered loading indicator styled with Menulix brand tokens.
class MenulixLoadingIndicator extends StatelessWidget {
  const MenulixLoadingIndicator({
    super.key,
    this.label,
    this.size = 28,
  });

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: const CircularProgressIndicator(strokeWidth: 2.8),
          ),
          if (label != null && label!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              label!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
