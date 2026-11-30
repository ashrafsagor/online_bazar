import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/order_model.dart';
import 'order_delivery_journey_animator.dart';

class OrderSummaryCard extends StatefulWidget {
  final OrderModel order;
  final VoidCallback onTrackTap;
  final VoidCallback? onCancelTap;
  final VoidCallback onBuyAgainTap;

  const OrderSummaryCard({
    super.key,
    required this.order,
    required this.onTrackTap,
    this.onCancelTap,
    required this.onBuyAgainTap,
  });

  @override
  State<OrderSummaryCard> createState() => _OrderSummaryCardState();
}

class _OrderSummaryCardState extends State<OrderSummaryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final order = widget.order;
    final previewItems = order.items.take(2).toList();
    final extraItemCount = order.items.length - previewItems.length;
    final canCancel =
        order.status == OrderStatus.pending ||
        order.status == OrderStatus.processing;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(
          color: _isExpanded ? AppColors.primary : colors.border,
          width: _isExpanded ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(AppSizes.radius16),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Order Number + Date + Status Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                order.orderNumber,
                                style: TextStyle(
                                  fontSize: AppSizes.fontBody,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: AppSizes.p6),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: AppSizes.iconXS,
                                color: colors.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.p2),
                          Text(
                            '${order.formattedDate} • ${order.totalItemCount} ${order.totalItemCount == 1 ? AppStrings.itemLabel : AppStrings.itemsLabel}',
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p10,
                        vertical: AppSizes.p4,
                      ),
                      decoration: BoxDecoration(
                        color: order.status.adaptiveBgColor(colors),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (order.status == OrderStatus.shipped) ...[
                            Container(
                              width: AppSizes.stockDotSize,
                              height: AppSizes.stockDotSize,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSizes.p4),
                          ],
                          Text(
                            order.status.label,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              fontWeight: FontWeight.w700,
                              color: order.status.adaptiveTextColor(colors),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p12),
                Divider(height: 1, color: colors.surfaceMuted),
                const SizedBox(height: AppSizes.p12),

                // Animated Expandable Live Delivery Journey (Seller -> Packaged -> Truck -> Home)
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: _isExpanded
                      ? OrderDeliveryJourneyAnimator(status: order.status)
                      : const SizedBox.shrink(),
                ),

                // Preview Items
                if (previewItems.isNotEmpty)
                  Column(
                    children: [
                      ...previewItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.p8),
                          child: Row(
                            children: [
                              Container(
                                width: AppSizes.orderItemThumbSize,
                                height: AppSizes.orderItemThumbSize,
                                decoration: BoxDecoration(
                                  color: colors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radius8,
                                  ),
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
                              const SizedBox(width: AppSizes.p10),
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
                                      '${item.formattedUnitPrice} × ${item.quantity}',
                                      style: TextStyle(
                                        fontSize: AppSizes.fontXXS,
                                        fontWeight: FontWeight.w500,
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
                                  fontWeight: FontWeight.w700,
                                  color: colors.textHeading,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (extraItemCount > 0)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.p8),
                            child: Text(
                              '+$extraItemCount more item${extraItemCount == 1 ? '' : 's'}',
                              style: TextStyle(
                                fontSize: AppSizes.fontXXS,
                                fontWeight: FontWeight.w600,
                                color: colors.primaryText,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                // Total & Payment Row
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p12,
                    vertical: AppSizes.p10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            size: AppSizes.iconXXS + AppSizes.p2,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            order.paymentBadgeText,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              fontWeight: FontWeight.w600,
                              color: colors.textBody,
                            ),
                          ),
                        ],
                      ),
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
                ),
                const SizedBox(height: AppSizes.p12),

                // Action Buttons Row: Track Delivery + Cancel / Buy Again
                Row(
                  children: [
                    if (canCancel && widget.onCancelTap != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onCancelTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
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
                          child: Text(
                            AppStrings.cancelOrderButton,
                            style: const TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p10),
                    ] else if (order.items.isNotEmpty) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onBuyAgainTap,
                          icon: const Icon(
                            Icons.replay_rounded,
                            size: AppSizes.iconXXS + AppSizes.p2,
                          ),
                          label: Text(
                            AppStrings.buyAgainButton,
                            style: const TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primaryText,
                            side: BorderSide(color: colors.primarySoftBorder),
                            backgroundColor: colors.primarySoftBg,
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
                    ],
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: widget.onTrackTap,
                        icon: const Icon(
                          Icons.local_shipping_outlined,
                          size: AppSizes.iconXS,
                        ),
                        label: Text(
                          AppStrings.trackDeliveryButton,
                          style: const TextStyle(
                            fontSize: AppSizes.fontCaption,
                            fontWeight: FontWeight.w700,
                          ),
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
