import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../home/presentation/widgets/home_search_bar.dart';
import '../../data/models/seller_models.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_bottom_nav_bar.dart';
import '../widgets/seller_nav_helper.dart';

class SellerProductsPage extends StatefulWidget {
  const SellerProductsPage({super.key});

  @override
  State<SellerProductsPage> createState() => _SellerProductsPageState();
}

class _SellerProductsPageState extends State<SellerProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _filterLabel(SellerInventoryFilter filter) {
    switch (filter) {
      case SellerInventoryFilter.all:
        return AppStrings.orderFilterAll;
      case SellerInventoryFilter.active:
        return AppStrings.filterActiveLabel;
      case SellerInventoryFilter.lowStock:
        return AppStrings.filterLowStockLabel;
      case SellerInventoryFilter.paused:
        return AppStrings.filterPausedLabel;
    }
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;

    return BlocProvider(
      create: (_) => SellerPortalCubit(),
      child: BlocConsumer<SellerPortalCubit, SellerPortalState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<SellerPortalCubit>();
          final filtered = state.filteredProducts;

          return Scaffold(
            backgroundColor: colors.background,
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                await context.push(AppRoutes.sellerProductForm);
                if (context.mounted) cubit.loadPortalData();
              },
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                AppStrings.addProductQuickAction
                    .replaceFirst(RegExp(r'^\+\s*'), '')
                    .trim(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.mobileShellMaxWidth,
                  ),
                  child: Column(
                    children: [
                      // Sticky Header
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.p16,
                          AppSizes.p12,
                          AppSizes.p16,
                          AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.myProductsTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSubtitle,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${state.products.length} ${AppStrings.itemsLabel} • ${state.shop.name}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontXXS,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.p12),
                            HomeSearchBar(
                              controller: _searchController,
                              hintText: AppStrings.searchSellerProductsHint,
                              onChanged: cubit.setProductSearchQuery,
                              onClear: () {
                                _searchController.clear();
                                cubit.setProductSearchQuery('');
                              },
                              onFilterTap: () {
                                final values = SellerInventoryFilter.values;
                                final next =
                                    values[(state.inventoryFilter.index + 1) %
                                        values.length];
                                cubit.setInventoryFilter(next);
                              },
                            ),
                            const SizedBox(height: AppSizes.p10),
                            SizedBox(
                              height: AppSizes.qtyControlButtonSize + 4,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: SellerInventoryFilter.values.map((
                                  filter,
                                ) {
                                  final selected =
                                      state.inventoryFilter == filter;
                                  final count = state.countProductsForFilter(
                                    filter,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSizes.p8,
                                    ),
                                    child: ChoiceChip(
                                      selected: selected,
                                      label: Text(
                                        '${_filterLabel(filter)} ($count)',
                                      ),
                                      onSelected: (_) =>
                                          cubit.setInventoryFilter(filter),
                                      selectedColor: AppColors.primary,
                                      backgroundColor: colors.surfaceSubtle,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primary
                                            : colors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.white
                                            : colors.textBody,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Product Inventory Cards
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: cubit.loadPortalData,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSizes.p16,
                              AppSizes.p16,
                              AppSizes.p16,
                              88,
                            ),
                            itemCount: filtered.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSizes.p12),
                            itemBuilder: (context, index) {
                              if (index == filtered.length) {
                                return Container(
                                  padding: const EdgeInsets.all(AppSizes.p14),
                                  decoration: BoxDecoration(
                                    color: colors.card,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius12,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppStrings.totalInventoryValueLabel,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        state.metrics.formattedInventoryValue,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontBody,
                                          fontWeight: FontWeight.w800,
                                          color: colors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final item = filtered[index];
                              return _SellerInventoryCard(
                                item: item,
                                onToggleActive: (val) =>
                                    cubit.toggleProductActive(
                                      item.product.id,
                                      val,
                                    ),
                                onIncrementStock: () =>
                                    cubit.adjustStock(item.product.id, 1),
                                onDecrementStock: () =>
                                    cubit.adjustStock(item.product.id, -1),
                                onQuickRestock: () =>
                                    cubit.adjustStock(item.product.id, 10),
                                onEditTap: () async {
                                  await context.push(
                                    AppRoutes.sellerProductForm,
                                    extra: item,
                                  );
                                  if (context.mounted) {
                                    cubit.loadPortalData();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: SellerBottomNavBar(
              currentIndex: 2,
              pendingOrdersCount: state.metrics.pendingOrdersCount,
              onTap: (index) => navigateSellerTab(
                context,
                index,
                currentIndex: 2,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SellerInventoryCard extends StatelessWidget {
  final SellerProductItem item;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onIncrementStock;
  final VoidCallback onDecrementStock;
  final VoidCallback onQuickRestock;
  final VoidCallback onEditTap;

  const _SellerInventoryCard({
    required this.item,
    required this.onToggleActive,
    required this.onIncrementStock,
    required this.onDecrementStock,
    required this.onQuickRestock,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final product = item.product;

    final Color stockBg = item.isOutOfStock
        ? colors.roseSoftBg
        : item.isLowStock
        ? colors.amberPillBg
        : colors.primarySoftBg;
    final Color stockFg = item.isOutOfStock
        ? AppColors.error
        : item.isLowStock
        ? colors.amberText
        : colors.primaryText;
    final String stockText = item.isOutOfStock
        ? '${AppStrings.outOfStockLabel} (0)'
        : item.isLowStock
        ? '⚠ ${product.stock} ${AppStrings.leftInStockSuffix}'
        : '${product.stock} ${AppStrings.leftInStockSuffix}';

    return Container(
      padding: const EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(
          color: item.isLowStock
              ? AppColors.secondary.withValues(alpha: 0.5)
              : colors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: AppSizes.p8,
            offset: const Offset(0, AppSizes.p2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: product.imageUrl.isNotEmpty
                    ? Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.inventory_2_outlined,
                          color: colors.textHint,
                        ),
                      )
                    : Icon(
                        Icons.inventory_2_outlined,
                        color: colors.textHint,
                      ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.fontSmall,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p6),
                        Switch.adaptive(
                          value: item.isActive,
                          onChanged: onToggleActive,
                          activeThumbColor: AppColors.white,
                          activeTrackColor: AppColors.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: AppSizes.p6,
                      runSpacing: AppSizes.p4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          product.sku,
                          style: TextStyle(
                            fontSize: AppSizes.fontMicro,
                            color: colors.textSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p6,
                            vertical: AppSizes.p2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.skySoftBg,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radius6,
                            ),
                          ),
                          child: Text(
                            AppStrings.localizedCategory(product.categoryName),
                            style: TextStyle(
                              fontSize: AppSizes.fontMicro,
                              fontWeight: FontWeight.w700,
                              color: colors.skyText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.p6),
                    Wrap(
                      spacing: AppSizes.p8,
                      runSpacing: AppSizes.p4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${product.formattedPrice} / ${product.unit}',
                          style: TextStyle(
                            fontSize: AppSizes.fontSmall,
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                        if (product.formattedStrikePrice != null)
                          Text(
                            product.formattedStrikePrice!,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              color: colors.textHint,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p8,
                            vertical: AppSizes.p2,
                          ),
                          decoration: BoxDecoration(
                            color: stockBg,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          child: Text(
                            stockText,
                            style: TextStyle(
                              fontSize: AppSizes.fontMicro,
                              fontWeight: FontWeight.w700,
                              color: stockFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),
          Divider(height: 1, color: colors.surfaceMuted),
          const SizedBox(height: AppSizes.p10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p4,
                      vertical: AppSizes.p2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppSizes.radius8),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: onDecrementStock,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.p4),
                            child: Icon(
                              Icons.remove_rounded,
                              size: AppSizes.p16,
                              color: colors.textBody,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p8,
                          ),
                          child: Text(
                            product.stock.toString(),
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onIncrementStock,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.p4),
                            child: Icon(
                              Icons.add_rounded,
                              size: AppSizes.p16,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.isLowStock || item.isOutOfStock) ...[
                    const SizedBox(width: AppSizes.p8),
                    TextButton(
                      onPressed: onQuickRestock,
                      style: TextButton.styleFrom(
                        backgroundColor: item.isOutOfStock
                            ? colors.roseSoftBg
                            : colors.amberSoftBg,
                        foregroundColor: item.isOutOfStock
                            ? AppColors.error
                            : colors.amberText,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p10,
                          vertical: AppSizes.p6,
                        ),
                        minimumSize: Size.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radius8),
                        ),
                      ),
                      child: Text(
                        item.isOutOfStock
                            ? AppStrings.addStockButton
                            : AppStrings.restockNowButton,
                        style: const TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              OutlinedButton.icon(
                onPressed: onEditTap,
                icon: const Icon(Icons.edit_outlined, size: AppSizes.p14),
                label: Text(AppStrings.editButton),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textLabel,
                  side: BorderSide(color: colors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p10,
                    vertical: AppSizes.p6,
                  ),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
