import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class ProductQuantityCard extends StatelessWidget {
  final int quantity;
  final int maxStock;
  final bool canDecrement;
  final bool canIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const ProductQuantityCard({
    super.key,
    required this.quantity,
    required this.maxStock,
    required this.canDecrement,
    required this.canIncrement,
    required this.onDecrement,
    required this.onIncrement,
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
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.quantityLabel,
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.p2),
                Text(
                  '${AppStrings.maxStockPrefix}$maxStock${AppStrings.maxStockSuffix}',
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSizes.p4),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppSizes.radius12),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                _QtyButton(
                  icon: Icons.remove_rounded,
                  isPrimary: false,
                  enabled: canDecrement,
                  onTap: onDecrement,
                ),
                SizedBox(
                  width: AppSizes.p32,
                  child: Text(
                    quantity.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                _QtyButton(
                  icon: Icons.add_rounded,
                  isPrimary: true,
                  enabled: canIncrement,
                  onTap: onIncrement,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final bool isPrimary;
  final bool enabled;
  final VoidCallback onTap;

  const _QtyButton({
    required this.icon,
    required this.isPrimary,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final backgroundColor = isPrimary
        ? (enabled ? AppColors.primary : colors.border)
        : colors.card;
    final iconColor = isPrimary
        ? AppColors.white
        : (enabled ? colors.textLabel : colors.textHint);

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppSizes.radius8),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppSizes.radius8),
        child: Container(
          width: AppSizes.qtyControlButtonSize,
          height: AppSizes.qtyControlButtonSize,
          decoration: isPrimary
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSizes.radius8),
                  border: Border.all(color: colors.border),
                ),
          child: Icon(
            icon,
            size: AppSizes.iconXXS,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
