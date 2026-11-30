import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../orders/data/models/order_model.dart';

class TrackOrderSummaryCard extends StatelessWidget {
  final OrderModel order;

  const TrackOrderSummaryCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final etaValue = order.status == OrderStatus.delivered
        ? AppStrings.orderFilterDelivered
        : order.status == OrderStatus.cancelled
        ? AppStrings.orderFilterCancelled
        : AppStrings.estimatedDeliveryWindow;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p20),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.orderReferenceLabel,
                    style: TextStyle(
                      fontSize: AppSizes.fontXXS,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p2),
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
                      const SizedBox(width: AppSizes.p4),
                      InkWell(
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(text: order.orderNumber),
                          );
                          if (context.mounted) {
                            AppSnackBar.showSuccess(
                              context,
                              AppStrings.orderIdCopiedMessage,
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSizes.p4),
                          child: Icon(
                            Icons.content_copy_rounded,
                            size: AppSizes.iconXXS + AppSizes.p2,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p6,
                ),
                decoration: BoxDecoration(
                  color: order.status.adaptiveBgColor(colors),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSizes.p8,
                      height: AppSizes.p8,
                      decoration: BoxDecoration(
                        color: order.status.adaptiveTextColor(colors),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p6),
                    Text(
                      order.status.label,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: order.status.adaptiveTextColor(colors),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p16),

          // Estimated Delivery Highlight Box
          Container(
            padding: const EdgeInsets.all(AppSizes.p14),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.backButtonSize,
                  height: AppSizes.backButtonSize,
                  decoration: BoxDecoration(
                    color: colors.primarySoftBg,
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    size: AppSizes.iconSmall + AppSizes.p2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.estimatedDeliveryTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p2),
                      Text(
                        etaValue,
                        style: TextStyle(
                          fontSize: AppSizes.fontSmall,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p10,
                    vertical: AppSizes.p6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppSizes.radius8),
                  ),
                  child: Text(
                    AppStrings.fastTrackBadge,
                    style: TextStyle(
                      fontSize: AppSizes.fontXXS,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.p12),

          // Placed & Payment Metadata Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: colors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: '${AppStrings.placedPrefix} '),
                      TextSpan(
                        text: order.formattedDate,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Flexible(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: colors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: '${AppStrings.paymentPrefix} '),
                      TextSpan(
                        text: order.paymentBadgeText,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
