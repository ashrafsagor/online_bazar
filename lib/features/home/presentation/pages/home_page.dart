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
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../product_details/presentation/pages/product_details_page.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/customer_bottom_nav_bar.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_category_chips.dart';
import '../widgets/home_filter_sheets.dart';
import '../widgets/home_promo_banner.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => HomeCubit()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthCubit, AuthState>(
            listener: (context, authState) {
              if (authState.status == AuthStatus.unauthenticated) {
                context.go(AppRoutes.login);
              }
            },
          ),
          BlocListener<HomeCubit, HomeState>(
            listenWhen: (previous, current) =>
                previous.feedbackMessage != current.feedbackMessage &&
                current.feedbackMessage != null,
            listener: (context, homeState) {
              if (homeState.feedbackMessage != null) {
                AppSnackBar.showSuccess(context, homeState.feedbackMessage!);
              }
            },
          ),
        ],
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            AppStrings.of(context);
            final homeCubit = context.read<HomeCubit>();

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
                        // 1. Sticky Top App Bar (Stitch Customer Marketplace)
                        HomeAppBar(
                          favoriteCount: state.favoriteProductIds.length,
                          onFavoritesTap: () async {
                            await context.push(AppRoutes.favorites);
                            if (context.mounted) {
                              homeCubit.syncUserActivity();
                            }
                          },
                          onNotificationTap: () {},
                        ),

                        // Main Scrollable Marketplace Content
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: homeCubit.loadMarketplaceData,
                            child: CustomScrollView(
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
                                      // 2. Search & Filter Bar
                                      HomeSearchBar(
                                        controller: _searchController,
                                        onChanged: homeCubit.updateSearchQuery,
                                        onClear: () {
                                          _searchController.clear();
                                          homeCubit.updateSearchQuery('');
                                        },
                                        onFilterTap: () => _openFilterSheet(
                                          context,
                                          homeCubit,
                                          state,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.p20),

                                      // 3. Promotional Product Carousel Slider
                                      if (state.allProducts.isNotEmpty) ...[
                                        HomePromoBanner(
                                          products: state.allProducts,
                                          onProductTap: (product) async {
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
                                              homeCubit.syncUserActivity();
                                            }
                                          },
                                          onExploreTap: () => homeCubit
                                              .selectCategory(
                                                AppConstants.catAllKey,
                                              ),
                                        ),
                                        const SizedBox(height: AppSizes.p20),
                                      ],

                                      // 4. Horizontal Scrollable Category Filter Chips
                                      HomeCategoryChips(
                                        selectedCategory:
                                            state.selectedCategory,
                                        onCategorySelected:
                                            homeCubit.selectCategory,
                                        onSeeAllTap: () => _openCategoriesSheet(
                                          context,
                                          homeCubit,
                                          state,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.p20),

                                      // 5. Section Header: Trending Today
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            AppStrings.trendingTodayTitle,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontBody,
                                              fontWeight: FontWeight.w800,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: AppSizes.p6),
                                          Text(
                                            '(${state.filteredProducts.length} ${AppStrings.itemsCountSuffix})',
                                            style: TextStyle(
                                              fontSize: AppSizes.fontCaption,
                                              fontWeight: FontWeight.w600,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSizes.p12),

                                      // 6. 2-Column Multi-Vendor Product Grid
                                      if (state.isLoading)
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: AppSizes.p48,
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        )
                                      else if (state.filteredProducts.isEmpty)
                                        _EmptyProductsView(
                                          onResetTap: () {
                                            _searchController.clear();
                                            homeCubit.resetFilters();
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
                                              cartQuantity: state
                                                  .cartQuantityFor(product.id),
                                              onFavoriteTap: () => homeCubit
                                                  .toggleFavorite(product),
                                              onAddToCartTap: () =>
                                                  homeCubit.addToCart(product),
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
                                                  homeCubit.syncUserActivity();
                                                }
                                              },
                                              onCardTap: () async {
                                                await context.push(
                                                  AppRoutes.productDetails,
                                                  extra: ProductDetailsArgs(
                                                    product: product,
                                                    isFavorite: state
                                                        .isFavorite(product.id),
                                                    initialCartCount:
                                                        state.totalCartItems,
                                                  ),
                                                );
                                                if (context.mounted) {
                                                  homeCubit.syncUserActivity();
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
                currentIndex: state.selectedNavIndex,
                cartBadgeCount: state.totalCartItems,
                onTap: (index) async {
                  if (index == 1 || index == 2) {
                    await context.push(AppRoutes.cart);
                    if (context.mounted) {
                      homeCubit.syncUserActivity();
                    }
                    return;
                  }
                  if (index == 3) {
                    await context.push(AppRoutes.orders);
                    if (context.mounted) {
                      homeCubit.syncUserActivity();
                    }
                    return;
                  }
                  if (index == 4) {
                    await context.push(AppRoutes.account);
                    if (context.mounted) {
                      homeCubit.syncUserActivity();
                    }
                    return;
                  }
                  homeCubit.selectBottomNav(index);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _openCategoriesSheet(
    BuildContext context,
    HomeCubit homeCubit,
    HomeState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radius24),
        ),
      ),
      builder: (_) => HomeCategoriesSheet(
        selectedCategory: state.selectedCategory,
        allProducts: state.allProducts,
        onCategorySelected: homeCubit.selectCategory,
      ),
    );
  }

  void _openFilterSheet(
    BuildContext context,
    HomeCubit homeCubit,
    HomeState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radius24),
        ),
      ),
      builder: (_) => HomeFilterSheet(
        state: state,
        onApply: ({
          required category,
          required sortOption,
          maxPrice,
          required onlyDiscounted,
          required onlyInStock,
        }) {
          homeCubit.applyFilterOptions(
            category: category,
            sortOption: sortOption,
            maxPrice: maxPrice,
            onlyDiscounted: onlyDiscounted,
            onlyInStock: onlyInStock,
          );
        },
        onReset: () {
          _searchController.clear();
          homeCubit.resetFilters();
        },
      ),
    );
  }
}

class _EmptyProductsView extends StatelessWidget {
  final VoidCallback onResetTap;

  const _EmptyProductsView({required this.onResetTap});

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
            Icons.search_off_rounded,
            size: AppSizes.iconLarge,
            color: colors.textHint,
          ),
          const SizedBox(height: AppSizes.p12),
          Text(
            AppStrings.noProductsFoundTitle,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSizes.p4),
          Text(
            AppStrings.noProductsFoundSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.p16),
          TextButton.icon(
            onPressed: onResetTap,
            icon: const Icon(Icons.refresh_rounded, size: AppSizes.iconXS),
            label: Text(AppStrings.resetFiltersButton),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
