import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

class ProductDeliveryCard extends StatelessWidget {
  final ProductModel product;

  const ProductDeliveryCard({super.key, required this.product});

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
            AppStrings.deliveryAndServiceHeader,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w700,
              color: colors.textHint,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: AppSizes.p12),
          _ServiceRow(
            icon: Icons.local_shipping_outlined,
            label: product.fastDispatch
                ? AppStrings.fastDeliveryTitle
                : AppStrings.standardDeliveryTitle,
            trailing: AppStrings.defaultDeliveryFee,
          ),
          const SizedBox(height: AppSizes.p10),
          _ServiceRow(
            icon: Icons.payments_outlined,
            label: product.codAllowed
                ? AppStrings.codAndBkashAvailable
                : AppStrings.onlinePaymentOnly,
          ),
          const SizedBox(height: AppSizes.p10),
          _ServiceRow(
            icon: Icons.autorenew_rounded,
            label: AppStrings.easyReturnGuarantee,
          ),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;

  const _ServiceRow({
    required this.icon,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Icon(icon, size: AppSizes.p16, color: AppColors.primary),
        const SizedBox(width: AppSizes.p10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w500,
              color: colors.textHeading,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}
