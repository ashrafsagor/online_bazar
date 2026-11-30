import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class CheckoutPaymentCard extends StatelessWidget {
  final String selectedMethod;
  final ValueChanged<String> onMethodSelected;

  const CheckoutPaymentCard({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.qtyControlButtonSize,
                height: AppSizes.qtyControlButtonSize,
                decoration: BoxDecoration(
                  color: colors.primarySoftBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: AppSizes.iconXS,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.paymentMethodTitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    AppStrings.codTitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontXXS,
                      color: colors.textHint,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),

          // Cash on Delivery (COD) — Sole Payment Method
          InkWell(
            onTap: () => onMethodSelected(AppConstants.paymentMethodCod),
            borderRadius: BorderRadius.circular(AppSizes.radius12),
            child: Container(
              padding: const EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: colors.primarySoftBg,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                border: Border.all(color: colors.primary),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.radio_button_checked_rounded,
                    size: AppSizes.iconSmall,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppSizes.p10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                AppStrings.codTitle,
                                style: TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.local_shipping_outlined,
                              size: AppSizes.p16,
                              color: colors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.p4),
                        Text(
                          AppStrings.codSubtitle,
                          style: TextStyle(
                            fontSize: AppSizes.fontXXS,
                            color: colors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
