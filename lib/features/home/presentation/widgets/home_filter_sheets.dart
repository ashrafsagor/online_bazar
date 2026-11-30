import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/category_chip_model.dart';
import '../../data/models/product_model.dart';
import '../cubit/home_state.dart';

/// Bottom sheet opened when tapping "See All" on Categories in HomePage.
class HomeCategoriesSheet extends StatelessWidget {
  final String selectedCategory;
  final List<ProductModel> allProducts;
  final ValueChanged<String> onCategorySelected;

  const HomeCategoriesSheet({
    super.key,
    required this.selectedCategory,
    required this.allProducts,
    required this.onCategorySelected,
  });

  int _countForCategory(String category) {
    if (category == AppConstants.catAllKey) return allProducts.length;
    return allProducts
        .where((p) => p.categoryName.toLowerCase() == category.toLowerCase())
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const categories = CategoryChipModel.defaultCategories;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p20,
          AppSizes.p12,
          AppSizes.p20,
          AppSizes.p24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: AppSizes.p40,
                height: AppSizes.p4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p16),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.browseCategoriesTitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontSubtitle,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p2),
                    Text(
                      AppStrings.browseCategoriesSubtitle,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),

            // 2-Column Categories Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSizes.p12,
                mainAxisSpacing: AppSizes.p12,
                childAspectRatio: 2.3,
              ),
              itemBuilder: (context, index) {
                final item = categories[index];
                final isSelected = selectedCategory == item.label;
                final count = _countForCategory(item.label);

                return Material(
                  color: isSelected ? colors.primarySoftBg : colors.card,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                  child: InkWell(
                    onTap: () {
                      onCategorySelected(item.label);
                      Navigator.of(context).pop();
                    },
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p12,
                        vertical: AppSizes.p10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : colors.border,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: AppSizes.p32,
                            height: AppSizes.p32,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : colors.surfaceMuted,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius8,
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              size: AppSizes.iconXS,
                              color: isSelected
                                  ? AppColors.white
                                  : item.iconColor,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppStrings.localizedCategory(item.label),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? colors.primaryText
                                        : colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '$count ${AppStrings.itemsCountSuffix}',
                                  style: TextStyle(
                                    fontSize: AppSizes.fontMicro,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet opened when tapping the Filter button next to the search bar.
/// Allows filtering by Sort Order (Popular, Price Low-High, Price High-Low),
/// Category, Max Price Slider, and Discount/In-Stock toggles.
class HomeFilterSheet extends StatefulWidget {
  final HomeState state;
  final void Function({
    required String category,
    required ProductSortOption sortOption,
    double? maxPrice,
    required bool onlyDiscounted,
    required bool onlyInStock,
  })
  onApply;
  final VoidCallback onReset;

  const HomeFilterSheet({
    super.key,
    required this.state,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<HomeFilterSheet> createState() => _HomeFilterSheetState();
}

class _HomeFilterSheetState extends State<HomeFilterSheet> {
  late String _selectedCategory;
  late ProductSortOption _selectedSort;
  late double _maxAllowedPrice;
  late double _selectedMaxPrice;
  late bool _onlyDiscounted;
  late bool _onlyInStock;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.state.selectedCategory;
    _selectedSort = widget.state.sortOption;
    _maxAllowedPrice = widget.state.highestProductPrice;
    _selectedMaxPrice =
        widget.state.maxPriceFilter != null &&
            widget.state.maxPriceFilter! <= _maxAllowedPrice
        ? widget.state.maxPriceFilter!
        : _maxAllowedPrice;
    _onlyDiscounted = widget.state.onlyDiscounted;
    _onlyInStock = widget.state.onlyInStock;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const categories = CategoryChipModel.defaultCategories;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p20,
          AppSizes.p12,
          AppSizes.p20,
          AppSizes.p24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: AppSizes.p40,
                height: AppSizes.p4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p16),

            // Header + Reset Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.filterOptionsTooltip,
                  style: TextStyle(
                    fontSize: AppSizes.fontSubtitle,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    widget.onReset();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: AppSizes.iconXXS,
                  ),
                  label: Text(AppStrings.resetFiltersButton),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    textStyle: const TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p12),

            // 1. Sort By (Popular, Price Low to High, Price High to Low)
            Text(
              AppStrings.isBangla ? 'সাজানোর ধরন (Sort By)' : 'Sort By',
              style: TextStyle(
                fontSize: AppSizes.fontCaption,
                fontWeight: FontWeight.w800,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            Wrap(
              spacing: AppSizes.p8,
              runSpacing: AppSizes.p8,
              children: ProductSortOption.values.map((option) {
                final isSelected = _selectedSort == option;
                final icon = switch (option) {
                  ProductSortOption.popular => Icons.local_fire_department_rounded,
                  ProductSortOption.priceLowToHigh =>
                    Icons.trending_up_rounded,
                  ProductSortOption.priceHighToLow =>
                    Icons.trending_down_rounded,
                };
                return ChoiceChip(
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedSort = option),
                  avatar: Icon(
                    icon,
                    size: AppSizes.iconXXS,
                    color: isSelected ? AppColors.white : colors.textSecondary,
                  ),
                  label: Text(option.label),
                  selectedColor: AppColors.primary,
                  backgroundColor: colors.card,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : colors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? AppColors.white : colors.textPrimary,
                  ),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSizes.p20),

            // 2. Price Range Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.isBangla ? 'সর্বোচ্চ দাম (Max Price)' : 'Max Price',
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w800,
                    color: colors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p10,
                    vertical: AppSizes.p4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primarySoftBg,
                    borderRadius: BorderRadius.circular(AppSizes.radius8),
                  ),
                  child: Text(
                    ProductModel.formatCurrency(_selectedMaxPrice),
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: colors.border,
                thumbColor: AppColors.primary,
                overlayColor: AppColors.primary.withValues(alpha: 0.15),
              ),
              child: Slider(
                min: 100.0,
                max: _maxAllowedPrice < 100.0 ? 100.0 : _maxAllowedPrice,
                divisions: 20,
                value: _selectedMaxPrice.clamp(
                  100.0,
                  _maxAllowedPrice < 100.0 ? 100.0 : _maxAllowedPrice,
                ),
                onChanged: (val) => setState(() => _selectedMaxPrice = val),
              ),
            ),
            const SizedBox(height: AppSizes.p12),

            // 3. Category Filter inside Sheet
            Text(
              AppStrings.categoriesHeader,
              style: TextStyle(
                fontSize: AppSizes.fontCaption,
                fontWeight: FontWeight.w800,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            Wrap(
              spacing: AppSizes.p8,
              runSpacing: AppSizes.p8,
              children: categories.map((cat) {
                final isSelected = _selectedCategory == cat.label;
                return ChoiceChip(
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = cat.label),
                  label: Text(AppStrings.localizedCategory(cat.label)),
                  selectedColor: AppColors.primary,
                  backgroundColor: colors.card,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : colors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.white : colors.textPrimary,
                  ),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSizes.p16),

            // 4. Quick Filter Switches (Discount Only & In Stock)
            Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    dense: true,
                    activeTrackColor: AppColors.primary,
                    value: _onlyDiscounted,
                    onChanged: (val) => setState(() => _onlyDiscounted = val),
                    title: Text(
                      AppStrings.isBangla
                          ? 'শুধুমাত্র ডিসকাউন্ট প্রোডাক্ট'
                          : 'Discounted Deals Only',
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.border),
                  SwitchListTile.adaptive(
                    dense: true,
                    activeTrackColor: AppColors.primary,
                    value: _onlyInStock,
                    onChanged: (val) => setState(() => _onlyInStock = val),
                    title: Text(
                      AppStrings.inStockLabel,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.p20),

            // 5. Apply Filter Button
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: () {
                  final effectiveMaxPrice =
                      (_selectedMaxPrice >= _maxAllowedPrice - 1)
                      ? null
                      : _selectedMaxPrice;
                  widget.onApply(
                    category: _selectedCategory,
                    sortOption: _selectedSort,
                    maxPrice: effectiveMaxPrice,
                    onlyDiscounted: _onlyDiscounted,
                    onlyInStock: _onlyInStock,
                  );
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check_rounded, size: AppSizes.iconXS),
                label: Text(AppStrings.applyButton),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
