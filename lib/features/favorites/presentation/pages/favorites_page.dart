import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../home/presentation/widgets/product_card.dart';
import '../../../product_details/presentation/pages/product_details_page.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      create: (_) => FavoritesCubit(),
      child: BlocConsumer<FavoritesCubit, FavoritesState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<FavoritesCubit>();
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
                      // Top App Bar
                      Container(
                        height: AppSizes.detailsAppBarHeight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => context.pop(),
                                  icon: Icon(
                                    Icons.arrow_back_rounded,
                                    color: colors.textLabel,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p4),
                                Text(
                                  state.products.isEmpty
                                      ? AppStrings.favoritesTitle
                                      : '${AppStrings.favoritesTitle} (${state.products.length})',
                                  style: TextStyle(
                                    fontSize: AppSizes.fontBody,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    await context.push(AppRoutes.cart);
                                    if (context.mounted) {
                                      cubit.loadFavorites();
                                    }
                                  },
                                  icon: Icon(
                                    Icons.shopping_cart_outlined,
                                    color: colors.textLabel,
                                  ),
                                ),
                                if (state.totalCartCount > 0)
                                  Positioned(
                                    top: AppSizes.p6,
                                    right: AppSizes.p6,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minWidth:
                                            AppSizes.notificationBadgeSize,
                                        minHeight:
                                            AppSizes.notificationBadgeSize,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: AppColors.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        state.totalCartCount.toString(),
                                        style: const TextStyle(
                                          fontSize: AppSizes.fontMicro,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Content Area
                      Expanded(
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : state.products.isEmpty
                            ? _EmptyFavoritesView(
                                onExploreTap: () => context.pop(),
                              )
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: cubit.loadFavorites,
                                child: GridView.builder(
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  itemCount: state.products.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: AppSizes.p12,
                                        mainAxisSpacing: AppSizes.p12,
                                        childAspectRatio:
                                            AppSizes.productGridAspectRatio,
                                      ),
                                  itemBuilder: (context, index) {
                                    final product = state.products[index];
                                    return ProductCard(
                                      product: product,
                                      isFavorite: true,
                                      cartQuantity: state.cartQuantityFor(
                                        product.id,
                                      ),
                                      onFavoriteTap: () =>
                                          cubit.removeFavorite(product),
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
                                          cubit.loadFavorites();
                                        }
                                      },
                                      onCardTap: () async {
                                        await context.push(
                                          AppRoutes.productDetails,
                                          extra: ProductDetailsArgs(
                                            product: product,
                                            isFavorite: true,
                                            initialCartCount:
                                                state.totalCartCount,
                                          ),
                                        );
                                        if (context.mounted) {
                                          cubit.loadFavorites();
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
          );
        },
      ),
    );
  }
}

class _EmptyFavoritesView extends StatelessWidget {
  final VoidCallback onExploreTap;

  const _EmptyFavoritesView({required this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.authLogoBoxSize,
              height: AppSizes.authLogoBoxSize,
              decoration: BoxDecoration(
                color: colors.roseSoftBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                size: AppSizes.iconMedium,
                color: AppColors.rose500,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            Text(
              AppStrings.emptyFavoritesTitle,
              style: TextStyle(
                fontSize: AppSizes.fontSubtitle,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              AppStrings.emptyFavoritesSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p20),
            ElevatedButton(
              onPressed: onExploreTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p24,
                  vertical: AppSizes.p12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
              ),
              child: Text(
                AppStrings.exploreMarketplaceButton,
                style: const TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
