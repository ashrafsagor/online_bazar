import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class ProductBottomActionBar extends StatelessWidget {
  final String formattedTotalPrice;
  final bool isSubmitting;
  final bool isOutOfStock;
  final VoidCallback onAddToCartTap;
  final VoidCallback onBuyNowTap;

  const ProductBottomActionBar({
    super.key,
    required this.formattedTotalPrice,
    required this.isSubmitting,
    required this.isOutOfStock,
    required this.onAddToCartTap,
    required this.onBuyNowTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.border),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: AppSizes.p16,
            offset: const Offset(0, -AppSizes.p4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.mobileShellMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p16,
                vertical: AppSizes.p10,
              ),
              child: Row(
                children: [
                  // Total Price Display
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 76),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.totalLabel,
                          style: TextStyle(
                            fontSize: AppSizes.fontMicro,
                            color: colors.textHint,
                          ),
                        ),
                        Text(
                          formattedTotalPrice,
                          style: TextStyle(
                            fontSize: AppSizes.fontSubtitle,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.p10),

                  // Outlined Add to Cart Button
                  OutlinedButton.icon(
                    onPressed: (isSubmitting || isOutOfStock)
                        ? null
                        : onAddToCartTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.textLabel,
                      side: BorderSide(color: colors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p14,
                        vertical: AppSizes.p12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      size: AppSizes.p16,
                    ),
                    label: Text(
                      AppStrings.addToCartLabel,
                      style: const TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p10),

                  // Primary Buy Now Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (isSubmitting || isOutOfStock)
                          ? null
                          : onBuyNowTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.p12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radius12,
                          ),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: AppSizes.p16,
                              height: AppSizes.p16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppStrings.buyNowLabel,
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: AppSizes.p16,
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
