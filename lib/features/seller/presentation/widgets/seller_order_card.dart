import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/seller_models.dart';

class SellerOrderCard extends StatelessWidget {
  final SellerOrderRecord record;
  final VoidCallback onOpenDetails;
  final VoidCallback? onAcceptTap;
  final VoidCallback? onRejectTap;
  final VoidCallback? onPackShipTap;

  const SellerOrderCard({
    super.key,
    required this.record,
    required this.onOpenDetails,
    this.onAcceptTap,
    this.onRejectTap,
    this.onPackShipTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final order = record.order;
    final isPending = order.status == OrderStatus.pending;
    final isProcessing = order.status == OrderStatus.processing;
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final extraCount = order.items.length > 1 ? order.items.length - 1 : 0;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(
          color: isPending
              ? AppColors.secondary.withValues(alpha: 0.45)
              : colors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onOpenDetails,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order Number + Timestamp + Status Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${order.orderNumber} • ${order.formattedDate}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p10,
                      vertical: AppSizes.p4,
                    ),
                    decoration: BoxDecoration(
                      color: order.status.adaptiveBgColor(colors),
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                    child: Text(
                      order.status.label,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w800,
                        color: order.status.adaptiveTextColor(colors),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p10),

              // Buyer Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p10,
                  vertical: AppSizes.p8,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: AppSizes.p16,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w700,
                              color: colors.textHeading,
                            ),
                          ),
                          Text(
                            order.recipientPhone,
                            style: TextStyle(
                              fontSize: AppSizes.fontMicro,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p8,
                        vertical: AppSizes.p2,
                      ),
                      decoration: BoxDecoration(
                        color: order.paymentStatus == 'paid'
                            ? colors.primarySoftBg
                            : colors.amberPillBg,
                        borderRadius: BorderRadius.circular(AppSizes.radius6),
                      ),
                      child: Text(
                        order.paymentBadgeText,
                        style: TextStyle(
                          fontSize: AppSizes.fontMicro,
                          fontWeight: FontWeight.w700,
                          color: order.paymentStatus == 'paid'
                              ? colors.primaryText
                              : colors.amberText,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.p6),
                    InkWell(
                      onTap: () => AppSnackBar.showSuccess(
                        context,
                        '${record.customerName} (${order.recipientPhone})',
                      ),
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.p4),
                        child: Icon(
                          Icons.call_outlined,
                          size: AppSizes.iconXS,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.p10),

              // Product Preview + Total
              Row(
                children: [
                  Container(
                    width: AppSizes.orderItemThumbSize - AppSizes.p4,
                    height: AppSizes.orderItemThumbSize - AppSizes.p4,
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppSizes.radius8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: firstItem != null && firstItem.productImage.isNotEmpty
                        ? Image.network(
                            firstItem.productImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.inventory_2_outlined,
                              size: AppSizes.iconXS,
                              color: colors.textHint,
                            ),
                          )
                        : Icon(
                            Icons.inventory_2_outlined,
                            size: AppSizes.iconXS,
                            color: colors.textHint,
                          ),
                  ),
                  const SizedBox(width: AppSizes.p10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstItem != null
                              ? '${firstItem.productTitle} × ${firstItem.quantity}'
                              : '${order.totalItemCount} ${AppStrings.itemsLabel}',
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
                          extraCount > 0
                              ? '+$extraCount more • ${order.deliveryAddress}'
                              : order.deliveryAddress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                    order.formattedTotal,
                    style: TextStyle(
                      fontSize: AppSizes.fontBody,
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                ],
              ),

              // Contextual Action Row
              if (isPending || isProcessing) ...[
                const SizedBox(height: AppSizes.p12),
                Row(
                  children: [
                    if (isPending && onRejectTap != null) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onRejectTap,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: AppSizes.iconXXS,
                          ),
                          label: Text(
                            AppStrings.rejectOrderButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: BorderSide(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: onAcceptTap,
                          icon: const Icon(
                            Icons.check_rounded,
                            size: AppSizes.iconXXS,
                          ),
                          label: Text(
                            AppStrings.acceptOrderButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else if (isProcessing && onPackShipTap != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onOpenDetails,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textLabel,
                            side: BorderSide(color: colors.border),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                          child: Text(AppStrings.orderDetailsLink),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: onPackShipTap,
                          icon: const Icon(
                            Icons.local_shipping_outlined,
                            size: AppSizes.iconXXS,
                          ),
                          label: Text(
                            AppStrings.markPackedShipButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
