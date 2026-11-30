import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../orders/data/models/order_model.dart';

class TrackDestinationCard extends StatelessWidget {
  final OrderModel order;

  const TrackDestinationCard({
    super.key,
    required this.order,
  });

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: AppSizes.iconSmall,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSizes.p8),
              Text(
                AppStrings.deliveryAddressTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),
          Padding(
            padding: const EdgeInsets.only(left: AppSizes.p24 + AppSizes.p4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.recipientPhone.isNotEmpty
                      ? '${AppStrings.primaryHomeAddress} • ${order.recipientPhone}'
                      : AppStrings.primaryHomeAddress,
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p4),
                Text(
                  order.deliveryAddress,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textSecondary,
                    height: 1.4,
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

class TrackOrderDetailsCard extends StatelessWidget {
  final OrderModel order;

  const TrackOrderDetailsCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shopCount = order.uniqueShopCount;
    final itemCount = order.totalItemCount;
    final countSummary =
        '$shopCount Shop${shopCount == 1 ? '' : 's'} • $itemCount Item${itemCount == 1 ? '' : 's'}';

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: AppSizes.iconSmall,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Flexible(
                      child: Text(
                        AppStrings.orderDetailsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontSmall,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p10,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  countSummary,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),
          ...order.items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: AppSizes.p8),
              padding: const EdgeInsets.all(AppSizes.p10),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
              ),
              child: Row(
                children: [
                  Container(
                    width: AppSizes.orderItemThumbSize,
                    height: AppSizes.orderItemThumbSize,
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(AppSizes.radius8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: item.productImage.isNotEmpty
                        ? Image.network(
                            item.productImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.shopping_bag_outlined,
                              size: AppSizes.iconSmall,
                              color: colors.textHint,
                            ),
                          )
                        : Icon(
                            Icons.shopping_bag_outlined,
                            size: AppSizes.iconSmall,
                            color: colors.textHint,
                          ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppSizes.fontCaption,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p2),
                        Text(
                          '${item.formattedUnitPrice} • Qty: ${item.quantity}',
                          style: TextStyle(
                            fontSize: AppSizes.fontXXS,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),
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
          ),
          Divider(height: AppSizes.p16, color: colors.surfaceMuted),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.totalAmountPaidLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              Text(
                order.formattedTotal,
                style: TextStyle(
                  fontSize: AppSizes.fontBody,
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
