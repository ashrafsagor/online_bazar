import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable header for Auth screens (Login & Sign Up) matching the Stitch design.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.local_mall_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          width: AppSizes.authLogoBoxSize,
          height: AppSizes.authLogoBoxSize,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary.withAlpha(38)
                : AppColors.primarySoftBg,
            borderRadius: BorderRadius.circular(AppSizes.radius16),
          ),
          child: Icon(
            icon,
            size: AppSizes.iconMedium,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSizes.p16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppSizes.fontHeadline,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: AppSizes.p8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w400,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}
