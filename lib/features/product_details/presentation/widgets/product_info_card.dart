import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

class ProductInfoCard extends StatelessWidget {
  final ProductModel product;

  const ProductInfoCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isInStock = product.stock > 0;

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
          // Category Badge & Stock Status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p8,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoftBg,
                  borderRadius: BorderRadius.circular(AppSizes.radius6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_offer_outlined,
                      size: AppSizes.fontCaption,
                      color: colors.primaryText,
                    ),
                    const SizedBox(width: AppSizes.p4),
                    Text(
                      AppStrings.localizedCategory(product.categoryName),
                      style: TextStyle(
                        fontSize: AppSizes.fontXXS,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p6),
                child: Text(
                  '•',
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textHint,
                  ),
                ),
              ),
              Text(
                isInStock
                    ? AppStrings.inStockLabel
                    : AppStrings.outOfStockLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w600,
                  color: isInStock ? AppColors.primary : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),

          // Product Title
          Text(
            product.title,
            style: TextStyle(
              fontSize: AppSizes.fontSubtitle,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
              height: 1.3,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: AppSizes.p8),

          // Rating Row
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: AppSizes.p16,
                color: AppColors.secondary,
              ),
              const SizedBox(width: AppSizes.p4),
              Text(
                product.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w700,
                  color: colors.amberText,
                ),
              ),
              const SizedBox(width: AppSizes.p6),
              Text(
                '(${product.reviewCount} ${AppStrings.reviewsSuffix})',
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  color: colors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),

          // Price & Savings Badge
          Container(
            padding: const EdgeInsets.only(top: AppSizes.p12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.surfaceMuted)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      product.formattedPrice,
                      style: TextStyle(
                        fontSize: AppSizes.fontTitle,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    if (product.formattedStrikePrice != null) ...[
                      const SizedBox(width: AppSizes.p8),
                      Text(
                        product.formattedStrikePrice!,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          color: colors.textHint,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.formattedSavings != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p8,
                      vertical: AppSizes.p4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primarySoftBg,
                      borderRadius: BorderRadius.circular(AppSizes.radius6),
                    ),
                    child: Text(
                      '${AppStrings.savePrefix}${product.formattedSavings!}',
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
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
