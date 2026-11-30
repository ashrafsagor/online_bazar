import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/category_chip_model.dart';

class HomeCategoryChips extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback? onSeeAllTap;

  const HomeCategoryChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const categories = CategoryChipModel.defaultCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header: CATEGORIES & See All
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.categoriesHeader,
              style: TextStyle(
                fontSize: AppSizes.fontCaption,
                fontWeight: FontWeight.w800,
                color: colors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
            GestureDetector(
              onTap:
                  onSeeAllTap ??
                  () => onCategorySelected(AppConstants.catAllKey),
              child: Text(
                AppStrings.seeAllLabel,
                style: TextStyle(
                  fontSize: AppSizes.fontXXS,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.p8),

        // Horizontal Scrollable Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(categories.length, (index) {
              final item = categories[index];
              final isSelected = selectedCategory == item.label;

              return Padding(
                padding: EdgeInsets.only(
                  right: index == categories.length - 1 ? 0 : AppSizes.p8,
                ),
                child: Material(
                  color: isSelected ? AppColors.primary : colors.card,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  child: InkWell(
                    onTap: () => onCategorySelected(item.label),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p14,
                        vertical: AppSizes.p8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : colors.border,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.22,
                                  ),
                                  blurRadius: AppSizes.p8,
                                  offset: const Offset(0, AppSizes.p2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: AppSizes.iconXXS,
                            color: isSelected
                                ? AppColors.white
                                : item.iconColor,
                          ),
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            AppStrings.localizedCategory(item.label),
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.white
                                  : colors.textLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
