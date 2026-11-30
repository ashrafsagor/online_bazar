import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';
import '../../data/models/category_model.dart';

class CategoryDirectoryCard extends StatelessWidget {
  final CategoryModel category;
  final int productCount;
  final double? minPrice;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryDirectoryCard({
    super.key,
    required this.category,
    required this.productCount,
    required this.minPrice,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final countLabel =
        '$productCount ${productCount == 1 ? AppStrings.itemLabel : AppStrings.itemsLabel}';
    final subtitle = minPrice != null
        ? '$countLabel • ${AppStrings.fromPricePrefix} ${ProductModel.formatCurrency(minPrice!)}'
        : countLabel;

    return Material(
      color: isSelected ? colors.primarySoftBg : colors.card,
      borderRadius: BorderRadius.circular(AppSizes.radius16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radius16),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.12),
                      blurRadius: AppSizes.p10,
                      offset: const Offset(0, AppSizes.p4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.02),
                      blurRadius: AppSizes.p6,
                      offset: const Offset(0, AppSizes.p2),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: AppSizes.categoryIconBoxSize,
                    height: AppSizes.categoryIconBoxSize,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : (context.isDarkMode
                                ? colors.surfaceMuted
                                : category.softBgColor),
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                    ),
                    child: Icon(
                      category.icon,
                      size: AppSizes.iconSmall,
                      color: isSelected
                          ? AppColors.white
                          : category.accentColor,
                    ),
                  ),
                  Container(
                    width: AppSizes.p24,
                    height: AppSizes.p24,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : colors.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSelected
                          ? Icons.check_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: AppSizes.iconTiny + AppSizes.p2,
                      color: isSelected
                          ? AppColors.white
                          : colors.textSecondary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.localizedCategory(category.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? colors.primaryText
                          : colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontXXS,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
