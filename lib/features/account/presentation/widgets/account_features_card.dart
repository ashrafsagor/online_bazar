import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class AccountFeaturesCard extends StatelessWidget {
  final int wishlistCount;
  final VoidCallback onWishlistTap;
  final VoidCallback onNotificationSettingsTap;
  final VoidCallback onHelpSupportTap;

  const AccountFeaturesCard({
    super.key,
    required this.wishlistCount,
    required this.onWishlistTap,
    required this.onNotificationSettingsTap,
    required this.onHelpSupportTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        children: [
          _FeatureTile(
            icon: Icons.favorite_rounded,
            iconColor: AppColors.rose500,
            iconBgColor: colors.roseSoftBg,
            title: AppStrings.wishlistAndSavedTitle,
            subtitle: AppStrings.wishlistAndSavedSubtitle,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p8,
                vertical: AppSizes.p2,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: Text(
                '$wishlistCount ${wishlistCount == 1 ? AppStrings.itemLabel : AppStrings.itemsLabel}',
                style: TextStyle(
                  fontSize: AppSizes.fontXXS,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ),
            onTap: onWishlistTap,
          ),
          Divider(height: 1, color: colors.surfaceMuted),
          _FeatureTile(
            icon: Icons.notifications_active_outlined,
            iconColor: colors.purpleText,
            iconBgColor: colors.purpleSoftBg,
            title: AppStrings.notificationSettingsTitle,
            subtitle: AppStrings.notificationSettingsSubtitle,
            onTap: onNotificationSettingsTap,
          ),
          Divider(height: 1, color: colors.surfaceMuted),
          _FeatureTile(
            icon: Icons.support_agent_rounded,
            iconColor: colors.amberText,
            iconBgColor: colors.amberSoftBg,
            title: AppStrings.helpSupportTitle,
            subtitle: AppStrings.helpSupportSubtitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 3.5,
                  backgroundColor: AppColors.primaryAccent,
                ),
                const SizedBox(width: AppSizes.p4),
                Text(
                  AppStrings.onlineStatusLabel,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                  ),
                ),
              ],
            ),
            onTap: onHelpSupportTap,
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p10),
        child: Row(
          children: [
            Container(
              width: AppSizes.qtyControlButtonSize,
              height: AppSizes.qtyControlButtonSize,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(AppSizes.radius8),
              ),
              child: Icon(icon, size: AppSizes.iconXS, color: iconColor),
            ),
            const SizedBox(width: AppSizes.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                      color: colors.textHeading,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSizes.p6),
              trailing!,
            ],
            const SizedBox(width: AppSizes.p4),
            Icon(
              Icons.chevron_right_rounded,
              size: AppSizes.iconSmall,
              color: colors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
