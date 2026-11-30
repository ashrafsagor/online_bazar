import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable inline success notice card (icon + bold title + message).
class SuccessNoticeCard extends StatelessWidget {
  final String title;
  final String message;

  const SuccessNoticeCard({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primary.withAlpha(38)
            : AppColors.primarySoftBg,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: AppSizes.p2),
            child: Icon(
              Icons.check_circle_rounded,
              size: AppSizes.iconSmall,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.p8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.successDark,
                  ),
                ),
                const SizedBox(height: AppSizes.p2),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    height: 1.3,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.successDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
