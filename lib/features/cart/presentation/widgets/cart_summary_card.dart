import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../cubit/cart_state.dart';

class CartSummaryCard extends StatelessWidget {
  final CartState state;

  const CartSummaryCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final voucherLabel = state.appliedVoucher.isNotEmpty
        ? '${AppStrings.platformVoucherLabel} (${state.appliedVoucher})'
        : AppStrings.platformVoucherLabel;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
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
          Text(
            AppStrings.cartSummaryHeader,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSizes.p12),
          _SummaryRow(
            label:
                '${AppStrings.itemsSubtotalLabel} (${state.selectedShopCount} Shops, ${state.selectedItemQuantity} Items)',
            value: state.formattedSubtotal,
          ),
          const SizedBox(height: AppSizes.p8),
          _SummaryRow(
            label: AppStrings.estimatedDeliveryLabel,
            value: state.formattedDeliveryFee,
          ),
          const SizedBox(height: AppSizes.p8),
          _SummaryRow(
            label: voucherLabel,
            value: '-${state.formattedDiscount}',
            isHighlight: true,
          ),
          const SizedBox(height: AppSizes.p12),
          Container(
            padding: const EdgeInsets.only(top: AppSizes.p12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.totalAmountLabel,
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      AppStrings.vatIncludedCaption,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        color: colors.textHint,
                      ),
                    ),
                  ],
                ),
                Text(
                  state.formattedTotalAmount,
                  style: TextStyle(
                    fontSize: AppSizes.fontSubtitle,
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textColor = isHighlight ? colors.primaryText : colors.textBody;
    final valueColor = isHighlight ? colors.primaryText : colors.textPrimary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w400,
              color: textColor,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
