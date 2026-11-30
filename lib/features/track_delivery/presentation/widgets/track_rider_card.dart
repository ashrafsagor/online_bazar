import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';

class TrackRiderCard extends StatelessWidget {
  const TrackRiderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: AppSizes.riderAvatarSize,
                height: AppSizes.riderAvatarSize,
                decoration: BoxDecoration(
                  color: colors.primarySoftBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.primarySoftBorder),
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: AppSizes.iconMedium,
                  color: colors.primaryText,
                ),
              ),
              Positioned(
                bottom: -AppSizes.p2,
                right: -AppSizes.p2,
                child: Container(
                  width: AppSizes.p20,
                  height: AppSizes.p20,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.card, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.two_wheeler_rounded,
                    size: AppSizes.fontXXS,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.defaultRiderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontSmall,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.p6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p6,
                        vertical: AppSizes.p2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.amberPillBg,
                        borderRadius: BorderRadius.circular(AppSizes.radius6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: AppSizes.fontCaption,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: AppSizes.p2),
                          Text(
                            '4.9',
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              fontWeight: FontWeight.w800,
                              color: colors.amberText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p2),
                Text(
                  AppStrings.defaultRiderSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.p8),
          Material(
            color: colors.surfaceMuted,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => AppSnackBar.showSuccess(
                context,
                '${AppStrings.callingRiderMessage} (${AppStrings.defaultRiderPhone})',
              ),
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: AppSizes.backButtonSize,
                height: AppSizes.backButtonSize,
                child: Icon(
                  Icons.call_outlined,
                  size: AppSizes.iconSmall,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.p8),
          Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => AppSnackBar.showSuccess(
                context,
                AppStrings.riderChatNote,
              ),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: AppSizes.backButtonSize,
                height: AppSizes.backButtonSize,
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: AppSizes.iconXS,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
