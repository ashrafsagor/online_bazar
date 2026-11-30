import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

class ProductSpecsCard extends StatelessWidget {
  final ProductModel product;

  const ProductSpecsCard({super.key, required this.product});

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.specificationsTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                AppStrings.detailsLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText,
                ),
              ),
            ],
          ),
          if (product.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.p10),
            Text(
              product.description,
              style: TextStyle(
                fontSize: AppSizes.fontCaption,
                color: colors.textBody,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: AppSizes.p12),
          Row(
            children: [
              Expanded(
                child: _SpecItem(
                  label: AppStrings.specCategoryLabel,
                  value: AppStrings.localizedCategory(product.categoryName),
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: _SpecItem(
                  label: AppStrings.specSkuLabel,
                  value: product.sku.isNotEmpty ? product.sku : 'OB-STD',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),
          Row(
            children: [
              Expanded(
                child: _SpecItem(
                  label: AppStrings.specPackSizeLabel,
                  value: product.unit,
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: _SpecItem(
                  label: AppStrings.specAvailabilityLabel,
                  value: product.stock > 0
                      ? '${product.stock} ${AppStrings.leftInStockSuffix}'
                      : AppStrings.outOfStockLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXXS,
            color: colors.textHint,
          ),
        ),
        const SizedBox(height: AppSizes.p2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w600,
            color: colors.textHeading,
          ),
        ),
      ],
    );
  }
}
