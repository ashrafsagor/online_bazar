import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../cubit/checkout_state.dart';

class CheckoutPriceDetailsCard extends StatelessWidget {
  final CheckoutState state;

  const CheckoutPriceDetailsCard({super.key, required this.state});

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.priceDetailsTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                AppStrings.pricesInBdtLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontXXS,
                  color: colors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),
          _PriceLine(
            label: AppStrings.itemsSubtotalLabel,
            value: state.formattedSubtotal,
          ),
          const SizedBox(height: AppSizes.p8),
          _PriceLine(
            label: AppStrings.multiVendorDeliveryFeeLabel,
            value: state.formattedDeliveryFee,
          ),
          const SizedBox(height: AppSizes.p8),
          _PriceLine(
            label: AppStrings.platformVoucherDiscountLabel,
            badgeText: state.voucherCode,
            value: '-${state.formattedDiscount}',
            isHighlight: true,
          ),
          const SizedBox(height: AppSizes.p12),
          Container(
            padding: const EdgeInsets.all(AppSizes.p12),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.grandTotalLabel,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      AppStrings.vatAndTaxesIncluded,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  state.formattedGrandTotal,
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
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

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final String? badgeText;
  final bool isHighlight;

  const _PriceLine({
    required this.label,
    required this.value,
    this.badgeText,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textBody,
                  ),
                ),
              ),
              if (badgeText != null && badgeText!.isNotEmpty) ...[
                const SizedBox(width: AppSizes.p6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p6,
                    vertical: AppSizes.p2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primarySoftBorder,
                    borderRadius: BorderRadius.circular(AppSizes.radius4),
                  ),
                  child: Text(
                    badgeText!,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w700,
            color: isHighlight ? colors.primary : colors.textHeading,
          ),
        ),
      ],
    );
  }
}
