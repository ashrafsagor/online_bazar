import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../orders/data/models/order_model.dart';

class AccountOrdersHubCard extends StatelessWidget {
  final int toPayCount;
  final int toShipCount;
  final int toReceiveCount;
  final int toReviewCount;
  final OrderModel? activeOrder;
  final VoidCallback onHistoryTap;
  final VoidCallback onTrackActiveTap;

  const AccountOrdersHubCard({
    super.key,
    required this.toPayCount,
    required this.toShipCount,
    required this.toReceiveCount,
    required this.toReviewCount,
    required this.activeOrder,
    required this.onHistoryTap,
    required this.onTrackActiveTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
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
          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSizes.p6,
                    height: AppSizes.p16,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Text(
                    AppStrings.myOrdersSectionTitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onHistoryTap,
                borderRadius: BorderRadius.circular(AppSizes.radius8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p4,
                    vertical: AppSizes.p2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.orderHistoryLink,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: colors.primaryText,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: AppSizes.iconXS,
                        color: colors.primaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),

          // 4-Column Quick Order Tiles
          Row(
            children: [
              Expanded(
                child: _OrderStageTile(
                  icon: Icons.credit_card_outlined,
                  label: AppStrings.toPayLabel,
                  count: toPayCount,
                  iconColor: colors.amberText,
                  softBgColor: colors.amberSoftBg,
                  badgeColor: AppColors.secondary,
                  onTap: onHistoryTap,
                ),
              ),
              Expanded(
                child: _OrderStageTile(
                  icon: Icons.inventory_2_outlined,
                  label: AppStrings.toShipLabel,
                  count: toShipCount,
                  iconColor: colors.primary,
                  softBgColor: colors.primarySoftBg,
                  badgeColor: AppColors.primary,
                  onTap: onHistoryTap,
                ),
              ),
              Expanded(
                child: _OrderStageTile(
                  icon: Icons.local_shipping_outlined,
                  label: AppStrings.toReceiveLabel,
                  count: toReceiveCount,
                  iconColor: colors.skyText,
                  softBgColor: colors.skySoftBg,
                  badgeColor: AppColors.accent,
                  onTap: onHistoryTap,
                ),
              ),
              Expanded(
                child: _OrderStageTile(
                  icon: Icons.rate_review_outlined,
                  label: AppStrings.toReviewLabel,
                  count: toReviewCount,
                  iconColor: colors.purpleText,
                  softBgColor: colors.purpleSoftBg,
                  badgeColor: AppColors.purple600,
                  onTap: onHistoryTap,
                ),
              ),
            ],
          ),

          // Active Delivery Micro-Banner
          if (activeOrder != null) ...[
            const SizedBox(height: AppSizes.p12),
            Material(
              color: colors.primarySoftBg,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              child: InkWell(
                onTap: onTrackActiveTap,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p10),
                  child: Row(
                    children: [
                      Container(
                        width: AppSizes.qtyControlButtonSize,
                        height: AppSizes.qtyControlButtonSize,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppSizes.radius8),
                        ),
                        child: const Icon(
                          Icons.two_wheeler_rounded,
                          size: AppSizes.iconXS,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(width: AppSizes.p10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.activeDeliveryBannerTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppSizes.fontCaption,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode
                                    ? colors.textPrimary
                                    : AppColors.successDark,
                              ),
                            ),
                            Text(
                              '${activeOrder!.orderNumber} • ${activeOrder!.status.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppSizes.fontXXS,
                                fontWeight: FontWeight.w600,
                                color: colors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: AppSizes.iconXS,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderStageTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color iconColor;
  final Color softBgColor;
  final Color badgeColor;
  final VoidCallback onTap;

  const _OrderStageTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.iconColor,
    required this.softBgColor,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.p6),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: AppSizes.categoryIconBoxSize + AppSizes.p4,
                  height: AppSizes.categoryIconBoxSize + AppSizes.p4,
                  decoration: BoxDecoration(
                    color: softBgColor,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.iconSmall + AppSizes.p2,
                    color: iconColor,
                  ),
                ),
                if (count > 0)
                  Positioned(
                    top: -AppSizes.p4,
                    right: -AppSizes.p4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: AppSizes.notificationBadgeSize,
                        minHeight: AppSizes.notificationBadgeSize,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p2,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.card, width: 1.5),
                      ),
                      child: Text(
                        count.toString(),
                        style: const TextStyle(
                          fontSize: AppSizes.fontMicro,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontXXS,
                fontWeight: FontWeight.w600,
                color: colors.textLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
