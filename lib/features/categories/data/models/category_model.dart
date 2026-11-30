import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class _CategoryVisualStyle {
  final IconData icon;
  final Color accentColor;
  final Color softBgColor;

  const _CategoryVisualStyle({
    required this.icon,
    required this.accentColor,
    required this.softBgColor,
  });
}

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String iconName;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.iconName,
    required this.sortOrder,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    final name = (map[AppConstants.colName] as String?)?.trim() ?? '';
    return CategoryModel(
      id: (map[AppConstants.colId] ?? '').toString(),
      name: name.isNotEmpty ? name : AppConstants.catAllKey,
      slug: (map[AppConstants.colSlug] as String?)?.trim() ?? '',
      iconName:
          (map[AppConstants.colIconName] as String?)?.trim() ?? 'category',
      sortOrder: _toInt(map[AppConstants.colSortOrder], fallback: 0),
    );
  }

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  _CategoryVisualStyle get _visualStyle {
    final key = '${slug.toLowerCase()} ${iconName.toLowerCase()} ${name.toLowerCase()}';
    if (key.contains('all') || key.contains('grid_view')) {
      return const _CategoryVisualStyle(
        icon: Icons.apps_rounded,
        accentColor: AppColors.primaryDark,
        softBgColor: AppColors.primarySoftBg,
      );
    }
    if (key.contains('grocer') || key.contains('shopping_basket')) {
      return const _CategoryVisualStyle(
        icon: Icons.shopping_basket_outlined,
        accentColor: AppColors.primary,
        softBgColor: AppColors.primarySoftBg,
      );
    }
    if (key.contains('electron') || key.contains('devices')) {
      return const _CategoryVisualStyle(
        icon: Icons.devices_outlined,
        accentColor: AppColors.accent,
        softBgColor: AppColors.vendorSky50,
      );
    }
    if (key.contains('fashion') || key.contains('checkroom')) {
      return const _CategoryVisualStyle(
        icon: Icons.checkroom_outlined,
        accentColor: AppColors.secondaryDark,
        softBgColor: AppColors.nagadBg,
      );
    }
    if (key.contains('fresh') || key.contains('produce') || key.contains('eco')) {
      return const _CategoryVisualStyle(
        icon: Icons.eco_outlined,
        accentColor: AppColors.primary,
        softBgColor: AppColors.primarySoftBg,
      );
    }
    if (key.contains('kitchen') || key.contains('home')) {
      return const _CategoryVisualStyle(
        icon: Icons.countertops_outlined,
        accentColor: AppColors.slate600,
        softBgColor: AppColors.slate100,
      );
    }
    return const _CategoryVisualStyle(
      icon: Icons.category_outlined,
      accentColor: AppColors.primary,
      softBgColor: AppColors.primarySoftBg,
    );
  }

  IconData get icon => _visualStyle.icon;
  Color get accentColor => _visualStyle.accentColor;
  Color get softBgColor => _visualStyle.softBgColor;

  static const List<CategoryModel> fallbackCategories = [
    CategoryModel(
      id: 'cat-all',
      name: AppConstants.catAllKey,
      slug: 'all',
      iconName: 'grid_view',
      sortOrder: 1,
    ),
    CategoryModel(
      id: 'cat-groceries',
      name: AppConstants.catGroceriesKey,
      slug: 'groceries',
      iconName: 'shopping_basket',
      sortOrder: 2,
    ),
    CategoryModel(
      id: 'cat-electronics',
      name: AppConstants.catElectronicsKey,
      slug: 'electronics',
      iconName: 'devices',
      sortOrder: 3,
    ),
    CategoryModel(
      id: 'cat-fashion',
      name: AppConstants.catFashionKey,
      slug: 'fashion',
      iconName: 'checkroom',
      sortOrder: 4,
    ),
    CategoryModel(
      id: 'cat-fresh-produce',
      name: AppConstants.catFreshProduceKey,
      slug: 'fresh-produce',
      iconName: 'eco',
      sortOrder: 5,
    ),
    CategoryModel(
      id: 'cat-home-kitchen',
      name: AppConstants.catHomeKitchenKey,
      slug: 'home-kitchen',
      iconName: 'kitchen',
      sortOrder: 6,
    ),
  ];
}
