import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isFavorite;
  final int cartQuantity;
  final VoidCallback onFavoriteTap;
  final VoidCallback onAddToCartTap;
  final VoidCallback onBuyNowTap;
  final VoidCallback? onCardTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.cartQuantity,
    required this.onFavoriteTap,
    required this.onAddToCartTap,
    required this.onBuyNowTap,
    this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final stockColor = product.isLowStock
        ? colors.amberText
        : colors.primaryText;
    final stockDotColor = product.isLowStock
        ? AppColors.secondary
        : AppColors.primaryAccent;

    return GestureDetector(
      onTap: onCardTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.p10),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(AppSizes.radius16),
          border: Border.all(color: colors.border),
          boxShadow: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: AppSizes.p8,
              offset: const Offset(0, AppSizes.p2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Flexible Product Image Container (Never overflows!)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (product.imageUrl.isNotEmpty)
                      Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _ImageFallback(),
                      )
                    else
                      const _ImageFallback(),

                    // Discount Badge (-25%)
                    if (product.hasDiscount)
                      Positioned(
                        top: AppSizes.p8,
                        left: AppSizes.p8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p6,
                            vertical: AppSizes.p2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.rose500,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radius4,
                            ),
                          ),
                          child: Text(
                            '-${product.discountPercentage}%',
                            style: const TextStyle(
                              fontSize: AppSizes.fontMicro,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),

                    // Favorite / Wishlist Button
                    Positioned(
                      top: AppSizes.p8,
                      right: AppSizes.p8,
                      child: Material(
                        color: colors.card.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onFavoriteTap,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: AppSizes.wishlistButtonSize,
                            height: AppSizes.wishlistButtonSize,
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: AppSizes.p16,
                              color: isFavorite
                                  ? AppColors.rose500
                                  : colors.textHint,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p8),

            // 2. Verified Vendor Tag (Stitch Sky Badge)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p6,
                vertical: AppSizes.p2,
              ),
              decoration: BoxDecoration(
                color: colors.skySoftBg,
                borderRadius: BorderRadius.circular(AppSizes.radius4),
                border: Border.all(color: colors.skyPillBg),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      product.shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w700,
                        color: colors.skyText,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p4),
                  const Icon(
                    Icons.verified_rounded,
                    size: AppSizes.iconTiny,
                    color: AppColors.accent,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.p4),

            // 3. Product Title (Fixed 2-line height for uniform alignment)
            SizedBox(
              height: AppSizes.p32,
              child: Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  fontWeight: FontWeight.w700,
                  color: colors.textHeading,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p4),

            // 4. Stock Pill
            Row(
              children: [
                Container(
                  width: AppSizes.stockDotSize,
                  height: AppSizes.stockDotSize,
                  decoration: BoxDecoration(
                    color: stockDotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSizes.p4),
                Expanded(
                  child: Text(
                    '${product.stock} ${AppStrings.leftInStockSuffix}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w600,
                      color: stockColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p6),

            // Lower Section: Price & Add to Cart Button
            Container(
              padding: const EdgeInsets.only(top: AppSizes.p6),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.surfaceMuted),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        product.formattedPrice,
                        style: TextStyle(
                          fontSize: AppSizes.fontSmall,
                          fontWeight: FontWeight.w800,
                          color: colors.brandTitle,
                        ),
                      ),
                      if (product.formattedStrikePrice != null) ...[
                        const SizedBox(width: AppSizes.p6),
                        Flexible(
                          child: Text(
                            product.formattedStrikePrice!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              fontWeight: FontWeight.w500,
                              color: colors.textHint,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSizes.p8),
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.addToCartButtonHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Outlined Add to Cart Button
                        OutlinedButton(
                          onPressed: onAddToCartTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primaryText,
                            side: BorderSide(
                              color: cartQuantity > 0
                                  ? colors.primary
                                  : colors.border,
                              width: 1.2,
                            ),
                            backgroundColor: cartQuantity > 0
                                ? colors.primarySoftBg
                                : colors.surface,
                            minimumSize: const Size(
                              AppSizes.p48,
                              AppSizes.addToCartButtonHeight,
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add_shopping_cart_rounded,
                                size: AppSizes.p16,
                              ),
                              if (cartQuantity > 0) ...[
                                const SizedBox(width: AppSizes.p4),
                                Text(
                                  cartQuantity.toString(),
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontXXS,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSizes.p8),

                        // Primary Direct Buy Button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onBuyNowTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              minimumSize: const Size(
                                0,
                                AppSizes.addToCartButtonHeight,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.p10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius12,
                                ),
                              ),
                            ),
                            child: Text(
                              AppStrings.buyNowLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: AppSizes.fontCaption,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.shopping_bag_outlined,
        size: AppSizes.iconLarge,
        color: context.colors.textHint,
      ),
    );
  }
}
