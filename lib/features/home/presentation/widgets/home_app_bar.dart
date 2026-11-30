import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class HomeAppBar extends StatelessWidget {
  final int unreadCount;
  final int favoriteCount;
  final VoidCallback? onFavoritesTap;
  final VoidCallback? onNotificationTap;

  const HomeAppBar({
    super.key,
    this.unreadCount = AppConstants.defaultUnreadNotifications,
    this.favoriteCount = 0,
    this.onFavoritesTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.border),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Brand Logo & App Name (Stitch Top Bar)
          Row(
            children: [
              Container(
                width: AppSizes.appBarLogoSize,
                height: AppSizes.appBarLogoSize,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: AppSizes.p8,
                      offset: const Offset(0, AppSizes.p2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_mall_outlined,
                  color: AppColors.white,
                  size: AppSizes.iconSmall,
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: AppSizes.fontSubtitle,
                  fontWeight: FontWeight.w800,
                  color: colors.brandTitle,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),

          // Right Actions: Wishlist & Notifications
          Row(
            children: [
              _AppBarBadgeIcon(
                icon: favoriteCount > 0
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: favoriteCount > 0
                    ? AppColors.rose500
                    : colors.textBody,
                badgeColor: AppColors.rose500,
                count: favoriteCount,
                tooltip: AppStrings.favoritesTooltip,
                onTap: onFavoritesTap,
              ),
              const SizedBox(width: AppSizes.p4),
              _AppBarBadgeIcon(
                icon: Icons.notifications_none_rounded,
                iconColor: colors.textBody,
                badgeColor: AppColors.secondary,
                count: unreadCount,
                onTap: onNotificationTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppBarBadgeIcon extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color badgeColor;
  final int count;
  final String? tooltip;
  final VoidCallback? onTap;

  const _AppBarBadgeIcon({
    required this.icon,
    required this.iconColor,
    required this.badgeColor,
    required this.count,
    this.tooltip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: iconColor, size: AppSizes.p24),
            if (count > 0)
              Positioned(
                top: -AppSizes.p2,
                right: -AppSizes.p2,
                child: Container(
                  width: AppSizes.notificationBadgeSize,
                  height: AppSizes.notificationBadgeSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.surface, width: 1.5),
                  ),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
