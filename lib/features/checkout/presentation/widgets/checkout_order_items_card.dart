import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/checkout_models.dart';

class CheckoutOrderItemsCard extends StatelessWidget {
  final List<CheckoutItem> items;
  final int shopCount;
  final int totalItemCount;
  final String formattedSubtotal;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const CheckoutOrderItemsCard({
    super.key,
    required this.items,
    required this.shopCount,
    required this.totalItemCount,
    required this.formattedSubtotal,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: context.isDarkMode ? Border.all(color: colors.border) : null,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Accordion Header
          InkWell(
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(AppSizes.radius8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: AppSizes.qtyControlButtonSize,
                      height: AppSizes.qtyControlButtonSize,
                      decoration: BoxDecoration(
                        color: colors.skySoftBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: AppSizes.iconXS,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.orderItemsTitle,
                          style: TextStyle(
                            fontSize: AppSizes.fontSmall,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          '$shopCount Shops, $totalItemCount Items',
                          style: TextStyle(
                            fontSize: AppSizes.fontXXS,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      formattedSubtotal,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: colors.textLabel,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p4),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: colors.textHint,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Accordion Items List
          if (isExpanded) ...[
            const SizedBox(height: AppSizes.p12),
            ...items.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: AppSizes.p10),
                padding: const EdgeInsets.all(AppSizes.p12),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: AppSizes.iconXXS,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: AppSizes.p6),
                        Text(
                          item.product.shopName,
                          style: TextStyle(
                            fontSize: AppSizes.fontCaption,
                            fontWeight: FontWeight.w700,
                            color: colors.textHeading,
                          ),
                        ),
                        const SizedBox(width: AppSizes.p6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p6,
                            vertical: AppSizes.p2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.skyPillBg,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          child: Text(
                            AppStrings.verifiedVendorBadge,
                            style: TextStyle(
                              fontSize: AppSizes.fontMicro,
                              fontWeight: FontWeight.w600,
                              color: colors.skyText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.p10),
                    Row(
                      children: [
                        Container(
                          width: AppSizes.checkoutThumbSize,
                          height: AppSizes.checkoutThumbSize,
                          decoration: BoxDecoration(
                            color: colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radius8,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: item.product.imageUrl.isNotEmpty
                              ? Image.network(
                                  item.product.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.shopping_bag_outlined,
                                    color: colors.textHint,
                                  ),
                                )
                              : Icon(
                                  Icons.shopping_bag_outlined,
                                  color: colors.textHint,
                                ),
                        ),
                        const SizedBox(width: AppSizes.p12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textHeading,
                                ),
                              ),
                              const SizedBox(height: AppSizes.p2),
                              Text(
                                'Qty: ${item.quantity} • ${item.product.unit}',
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXS,
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSizes.p4),
                              Text(
                                item.formattedLineTotal,
                                style: TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
