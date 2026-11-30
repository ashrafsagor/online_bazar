import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class CategoryChipModel {
  final String label;
  final IconData icon;
  final Color iconColor;

  const CategoryChipModel({
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  static const List<CategoryChipModel> defaultCategories = [
    CategoryChipModel(
      label: AppConstants.catAllKey,
      icon: Icons.apps_rounded,
      iconColor: AppColors.primary,
    ),
    CategoryChipModel(
      label: AppConstants.catGroceriesKey,
      icon: Icons.shopping_basket_outlined,
      iconColor: AppColors.primary,
    ),
    CategoryChipModel(
      label: AppConstants.catElectronicsKey,
      icon: Icons.devices_outlined,
      iconColor: AppColors.accent,
    ),
    CategoryChipModel(
      label: AppConstants.catFashionKey,
      icon: Icons.checkroom_outlined,
      iconColor: AppColors.secondaryDark,
    ),
    CategoryChipModel(
      label: AppConstants.catFreshProduceKey,
      icon: Icons.eco_outlined,
      iconColor: AppColors.primary,
    ),
    CategoryChipModel(
      label: AppConstants.catHomeKitchenKey,
      icon: Icons.countertops_outlined,
      iconColor: AppColors.slate600,
    ),
  ];
}
