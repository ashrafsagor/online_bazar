import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../home/data/models/product_model.dart';
import '../cubit/product_details_cubit.dart';
import '../cubit/product_details_state.dart';
import '../widgets/product_bottom_action_bar.dart';
import '../widgets/product_delivery_card.dart';
import '../widgets/product_details_app_bar.dart';
import '../widgets/product_image_showcase.dart';
import '../widgets/product_info_card.dart';
import '../widgets/product_quantity_card.dart';
import '../widgets/product_reviews_card.dart';
import '../widgets/product_reviews_sheets.dart';
import '../widgets/product_seller_card.dart';
import '../widgets/product_specs_card.dart';
import 'store_products_page.dart';

class ProductDetailsArgs {
  final ProductModel product;
  final bool isFavorite;
  final int initialCartCount;

  const ProductDetailsArgs({
    required this.product,
    this.isFavorite = false,
    this.initialCartCount = 0,
  });
}

class ProductDetailsPage extends StatelessWidget {
  final ProductDetailsArgs args;

  const ProductDetailsPage({
    super.key,
    required this.args,
  });

  Future<void> _shareProduct(BuildContext context, ProductModel product) async {
    final shareUrl = 'https://onlinebazar.bd/product/${product.id}';
    final shareMessage =
        '${product.title} — ${product.formattedPrice}\n'
        'Sold by ${product.shopName} on ${AppStrings.appName}\n'
        '$shareUrl';

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareMessage,
          subject: '${product.title} | ${AppStrings.appName}',
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: shareMessage));
      if (context.mounted) {
        AppSnackBar.showSuccess(
          context,
          'Product share link copied to clipboard!',
        );
      }
    }
  }

  void _openWriteReviewSheet(
    BuildContext context,
    ProductDetailsCubit cubit,
    ProductDetailsState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WriteReviewBottomSheet(
        productTitle: state.product.title,
        onSubmit: (rating, comment) => cubit.submitCustomerReview(
          rating: rating,
          comment: comment,
        ),
      ),
    );
  }

  void _openAllReviewsSheet(
    BuildContext context,
    ProductDetailsCubit cubit,
    ProductDetailsState state,
  ) {
    final effectiveCount = state.reviews.length > state.product.reviewCount
        ? state.reviews.length
        : state.product.reviewCount;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AllReviewsBottomSheet(
        averageRating: state.product.rating,
        totalReviewCount: effectiveCount,
        reviews: state.reviews,
        eligibility: state.reviewEligibility,
        onWriteReviewTap: () => _openWriteReviewSheet(context, cubit, state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      create: (_) => ProductDetailsCubit(
        product: args.product,
        initialIsFavorite: args.isFavorite,
        initialCartCount: args.initialCartCount,
      ),
      child: BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<ProductDetailsCubit>();

          return Scaffold(
            backgroundColor: context.colors.background,
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.mobileShellMaxWidth,
                  ),
                  child: Column(
                    children: [
                      // Top Sticky App Bar
                      ProductDetailsAppBar(
                        isFavorite: state.isFavorite,
                        cartCount: state.totalCartCount,
                        onBackTap: () => context.pop(),
                        onShareTap: () => _shareProduct(context, state.product),
                        onFavoriteTap: cubit.toggleFavorite,
                        onCartTap: () async {
                          await context.push(AppRoutes.cart);
                          if (context.mounted) {
                            cubit.syncLatestStatus();
                          }
                        },
                      ),

                      // Main Scrollable Sections
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSizes.p16,
                            AppSizes.p12,
                            AppSizes.p16,
                            AppSizes.p24,
                          ),
                          children: [
                            // 1. Hero Image Showcase & Thumbnails
                            ProductImageShowcase(
                              product: state.product,
                              selectedIndex: state.selectedImageIndex,
                              onThumbnailTap: cubit.selectImage,
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // 2. Category, Title, Rating & Pricing
                            ProductInfoCard(product: state.product),
                            const SizedBox(height: AppSizes.p16),

                            // 3. Verified Seller Store Card -> Opens Seller Storefront
                            ProductSellerCard(
                              product: state.product,
                              onVisitStoreTap: () async {
                                await context.push(
                                  AppRoutes.store,
                                  extra: StoreProductsArgs(
                                    shopId: state.product.shopId,
                                    shopName: state.product.shopName,
                                  ),
                                );
                                if (context.mounted) {
                                  cubit.syncLatestStatus();
                                }
                              },
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // 4. Quantity Stepper & Stock Card
                            ProductQuantityCard(
                              quantity: state.quantity,
                              maxStock: state.product.stock,
                              canDecrement: state.canDecrement,
                              canIncrement: state.canIncrement,
                              onDecrement: cubit.decrementQuantity,
                              onIncrement: cubit.incrementQuantity,
                            ),
                            const SizedBox(height: AppSizes.p16),

                            // 5. Delivery & Service Card
                            ProductDeliveryCard(product: state.product),
                            const SizedBox(height: AppSizes.p16),

                            // 6. Specifications & Description Card
                            ProductSpecsCard(product: state.product),
                            const SizedBox(height: AppSizes.p16),

                            // 7. Verified Customer Reviews Card
                            ProductReviewsCard(
                              reviewCount: state.product.reviewCount,
                              reviews: state.reviews,
                              eligibility: state.reviewEligibility,
                              onViewAllTap: () =>
                                  _openAllReviewsSheet(context, cubit, state),
                              onWriteReviewTap: () =>
                                  _openWriteReviewSheet(context, cubit, state),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: ProductBottomActionBar(
              formattedTotalPrice: state.formattedTotalPrice,
              isSubmitting: state.isSubmittingCart,
              isOutOfStock: state.product.stock <= 0,
              onAddToCartTap: () => cubit.addToCart(buyNow: false),
              onBuyNowTap: () async {
                if (state.quantity <= 0) return;
                await context.push(
                  AppRoutes.checkout,
                  extra: CheckoutArgs(
                    items: [
                      CheckoutItem(
                        product: state.product,
                        quantity: state.quantity,
                      ),
                    ],
                    isFromCart: false,
                  ),
                );
                if (context.mounted) {
                  cubit.syncLatestStatus();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
