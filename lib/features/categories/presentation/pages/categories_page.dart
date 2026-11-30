import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../home/presentation/widgets/customer_bottom_nav_bar.dart';
import '../../../home/presentation/widgets/home_search_bar.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../../../product_details/presentation/pages/product_details_page.dart';
import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../widgets/category_directory_card.dart';

class CategoriesPage extends StatefulWidget {
  final String? initialCategory;

  const CategoriesPage({
    super.key,
    this.initialCategory,
  });

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      create: (_) => CategoriesCubit(initialCategory: widget.initialCategory),
      child: BlocConsumer<CategoriesCubit, CategoriesState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<CategoriesCubit>();
          final activeSectionTitle =
              state.selectedCategory == AppConstants.catAllKey
              ? AppStrings.allProductsLabel
              : '${AppStrings.localizedCategory(state.selectedCategory)} ${AppStrings.productsInSuffix}';

          final colors = context.colors;

          return Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.mobileShellMaxWidth,
                  ),
                  child: Column(
                    children: [
                      // Sticky Top Header
                      _CategoriesAppBar(
                        favoriteCount: state.favoriteCount,
                        cartCount: state.totalCartItems,
                        onBackTap: () => _navigateHome(context),
                        onFavoritesTap: () async {
                          await context.push(AppRoutes.favorites);
                          if (context.mounted) {
                            cubit.syncUserActivity();
                          }
                        },
                        onCartTap: () async {
                          await context.push(AppRoutes.cart);
                          if (context.mounted) {
                            cubit.syncUserActivity();
                          }
                        },
                      ),

                      // Main Scrollable Categories + Filtered Products
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: cubit.loadCategoriesData,
                          child: CustomScrollView(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSizes.p16,
                                  AppSizes.p12,
                                  AppSizes.p16,
                                  AppSizes.p24,
                                ),
                                sliver: SliverList(
                                  delegate: SliverChildListDelegate([
                                    // Search & Sort Bar
                                    HomeSearchBar(
                                      controller: _searchController,
                                      hintText: AppStrings.searchCategoriesHint,
                                      onChanged: cubit.updateSearchQuery,
                                      onClear: () {
                                        _searchController.clear();
                                        cubit.updateSearchQuery('');
                                      },
                                      onFilterTap: cubit.cycleSortOption,
                                    ),
                                    const SizedBox(height: AppSizes.p20),

                                    // Departments Directory Header
                                    Text(
                                      AppStrings.departmentsSectionTitle,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textSecondary,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.p10),

                                    // 2-Column Category Directory Grid
                                    if (state.isLoading &&
                                        state.categories.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSizes.p32,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      )
                                    else
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount:
                                            state.visibleCategories.length,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: AppSizes.p12,
                                              mainAxisSpacing: AppSizes.p12,
                                              mainAxisExtent:
                                                  AppSizes.categoryCardHeight,
                                            ),
                                        itemBuilder: (context, index) {
                                          final category =
                                              state.visibleCategories[index];
                                          return CategoryDirectoryCard(
                                            category: category,
                                            productCount: state.productCountFor(
                                              category.name,
                                            ),
                                            minPrice: state.minPriceFor(
                                              category.name,
                                            ),
                                            isSelected:
                                                state.selectedCategory ==
                                                category.name,
                                            onTap: () => cubit.selectCategory(
                                              category.name,
                                            ),
                                          );
                                        },
                                      ),
                                    const SizedBox(height: AppSizes.p24),

                                    // Active Category Products Header + Sort Pill
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.baseline,
                                            textBaseline:
                                                TextBaseline.alphabetic,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  activeSectionTitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: AppSizes.fontBody,
                                                    fontWeight: FontWeight.w800,
                                                    color: colors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: AppSizes.p6),
                                              Text(
                                                '(${state.filteredProducts.length})',
                                                style: TextStyle(
                                                  fontSize:
                                                      AppSizes.fontCaption,
                                                  fontWeight: FontWeight.w700,
                                                  color: colors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppSizes.p8),
                                        Material(
                                          color: colors.card,
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radius8,
                                          ),
                                          child: InkWell(
                                            onTap: cubit.cycleSortOption,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radius8,
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSizes.p10,
                                                    vertical: AppSizes.p6,
                                                  ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppSizes.radius8,
                                                    ),
                                                border: Border.all(
                                                  color: colors.border,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    state.sortOption.label,
                                                    style: TextStyle(
                                                      fontSize:
                                                          AppSizes.fontCaption,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: colors.textBody,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: AppSizes.p4,
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .keyboard_arrow_down_rounded,
                                                    size: AppSizes.iconXXS,
                                                    color: colors.textBody,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSizes.p12),

                                    // Filtered Product Grid or Empty Category State
                                    if (state.isLoading)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSizes.p32,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      )
                                    else if (state.filteredProducts.isEmpty)
                                      _EmptyCategoryProductsView(
                                        onResetTap: () {
                                          _searchController.clear();
                                          cubit.resetFilters();
                                        },
                                      )
                                    else
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount:
                                            state.filteredProducts.length,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: AppSizes.p12,
                                              mainAxisSpacing: AppSizes.p12,
                                              childAspectRatio: AppSizes
                                                  .productGridAspectRatio,
                                            ),
                                        itemBuilder: (context, index) {
                                          final product =
                                              state.filteredProducts[index];
                                          return ProductCard(
                                            product: product,
                                            isFavorite: state.isFavorite(
                                              product.id,
                                            ),
                                            cartQuantity: state.cartQuantityFor(
                                              product.id,
                                            ),
                                            onFavoriteTap: () =>
                                                cubit.toggleFavorite(product),
                                            onAddToCartTap: () =>
                                                cubit.addToCart(product),
                                            onBuyNowTap: () async {
                                              await context.push(
                                                AppRoutes.checkout,
                                                extra: CheckoutArgs(
                                                  items: [
                                                    CheckoutItem(
                                                      product: product,
                                                      quantity: 1,
                                                    ),
                                                  ],
                                                  isFromCart: false,
                                                ),
                                              );
                                              if (context.mounted) {
                                                cubit.syncUserActivity();
                                              }
                                            },
                                            onCardTap: () async {
                                              await context.push(
                                                AppRoutes.productDetails,
                                                extra: ProductDetailsArgs(
                                                  product: product,
                                                  isFavorite: state.isFavorite(
                                                    product.id,
                                                  ),
                                                  initialCartCount:
                                                      state.totalCartItems,
                                                ),
                                              );
                                              if (context.mounted) {
                                                cubit.syncUserActivity();
                                              }
                                            },
                                          );
                                        },
                                      ),
                                  ]),
                                ),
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
            bottomNavigationBar: CustomerBottomNavBar(
              currentIndex: 1,
              cartBadgeCount: state.totalCartItems,
              onTap: (index) async {
                if (index == 0) {
                  _navigateHome(context);
                  return;
                }
                if (index == 1) {
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  }
                  return;
                }
                if (index == 2) {
                  await context.push(AppRoutes.cart);
                  if (context.mounted) {
                    cubit.syncUserActivity();
                  }
                  return;
                }
                if (index == 3) {
                  await context.push(AppRoutes.orders);
                  if (context.mounted) {
                    cubit.syncUserActivity();
                  }
                  return;
                }
                if (index == 4) {
                  await context.push(AppRoutes.account);
                  if (context.mounted) {
                    cubit.syncUserActivity();
                  }
                }
              },
            ),
          );
        },
      ),
    );
  }

  void _navigateHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}

class _CategoriesAppBar extends StatelessWidget {
  final int favoriteCount;
  final int cartCount;
  final VoidCallback onBackTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onCartTap;

  const _CategoriesAppBar({
    required this.favoriteCount,
    required this.cartCount,
    required this.onBackTap,
    required this.onFavoritesTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p8,
        AppSizes.p8,
        AppSizes.p8,
        AppSizes.p10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.border),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: colors.textLabel,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.browseCategoriesTitle,
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    height: 1.15,
                  ),
                ),
                Text(
                  AppStrings.browseCategoriesSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _TopBadgeButton(
            icon: favoriteCount > 0
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: favoriteCount > 0
                ? AppColors.rose500
                : colors.textBody,
            badgeCount: favoriteCount,
            badgeColor: AppColors.rose500,
            tooltip: AppStrings.favoritesTooltip,
            onTap: onFavoritesTap,
          ),
          _TopBadgeButton(
            icon: Icons.shopping_cart_outlined,
            iconColor: colors.textBody,
            badgeCount: cartCount,
            badgeColor: AppColors.secondary,
            tooltip: AppStrings.navCart,
            onTap: onCartTap,
          ),
        ],
      ),
    );
  }
}

class _TopBadgeButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int badgeCount;
  final Color badgeColor;
  final String tooltip;
  final VoidCallback onTap;

  const _TopBadgeButton({
    required this.icon,
    required this.iconColor,
    required this.badgeCount,
    required this.badgeColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onTap,
          tooltip: tooltip,
          icon: Icon(
            icon,
            size: AppSizes.iconSmall + AppSizes.p2,
            color: iconColor,
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: AppSizes.p6,
            right: AppSizes.p6,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: AppSizes.notificationBadgeSize,
                  minHeight: AppSizes.notificationBadgeSize,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.surface,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : badgeCount.toString(),
                  style: const TextStyle(
                    fontSize: AppSizes.fontMicro,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyCategoryProductsView extends StatelessWidget {
  final VoidCallback onResetTap;

  const _EmptyCategoryProductsView({required this.onResetTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p24),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.category_outlined,
            size: AppSizes.iconLarge,
            color: colors.textHint,
          ),
          const SizedBox(height: AppSizes.p12),
          Text(
            AppStrings.emptyCategoryTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSizes.p4),
          Text(
            AppStrings.emptyCategorySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.p16),
          TextButton.icon(
            onPressed: onResetTap,
            icon: const Icon(Icons.apps_rounded, size: AppSizes.iconXS),
            label: Text(AppStrings.browseAllCategoriesButton),
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
