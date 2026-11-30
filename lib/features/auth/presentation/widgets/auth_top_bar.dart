import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// Top bar with a circular back button and a centered "Account Recovery" label,
/// matching the Stitch Forgot Password design.
class AuthTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final String? title;

  const AuthTopBar({
    super.key,
    required this.onBack,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Material(
          color: isDark ? AppColors.surfaceDark : AppColors.slate100,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onBack,
            child: SizedBox(
              width: AppSizes.backButtonSize,
              height: AppSizes.backButtonSize,
              child: Icon(
                Icons.arrow_back_rounded,
                size: AppSizes.iconSmall,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textLabelLight,
              ),
            ),
          ),
        ),
        Text(
          (title ?? l10n.accountRecoveryLabel).toUpperCase(),
          style: const TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppColors.textHintLight,
          ),
        ),
        // Keeps the title optically centered (mirrors the back button width).
        const SizedBox(
          width: AppSizes.backButtonSize,
          height: AppSizes.backButtonSize,
        ),
      ],
    );
  }
}
