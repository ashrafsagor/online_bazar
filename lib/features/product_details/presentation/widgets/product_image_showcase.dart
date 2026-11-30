import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

class ProductImageShowcase extends StatelessWidget {
  final ProductModel product;
  final int selectedIndex;
  final ValueChanged<int> onThumbnailTap;

  const ProductImageShowcase({
    super.key,
    required this.product,
    required this.selectedIndex,
    required this.onThumbnailTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gallery = _buildGalleryUrls(product);
    final activeUrl = gallery[selectedIndex.clamp(0, gallery.length - 1)];

    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        border: Border.all(color: colors.border),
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
          // Hero Image Frame with Discount Badge
          SizedBox(
            width: double.infinity,
            height: AppSizes.detailsHeroImageHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [colors.surfaceMuted, colors.border],
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: activeUrl.isNotEmpty
                      ? Image.network(
                          activeUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _HeroFallback(),
                        )
                      : const _HeroFallback(),
                ),
                if (product.hasDiscount)
                  Positioned(
                    top: AppSizes.p10,
                    left: AppSizes.p10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p10,
                        vertical: AppSizes.p4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                      child: Text(
                        '-${product.discountPercentage}%${AppStrings.offSuffix}',
                        style: const TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Thumbnail Gallery Strip
          const SizedBox(height: AppSizes.p12),
          Container(
            padding: const EdgeInsets.only(top: AppSizes.p8),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.surfaceMuted)),
            ),
            child: SizedBox(
              height: AppSizes.detailsThumbSize,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: gallery.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSizes.p10),
                itemBuilder: (context, index) {
                  final isSelected = index == selectedIndex;
                  return GestureDetector(
                    onTap: () => onThumbnailTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: AppSizes.detailsThumbSize,
                      height: AppSizes.detailsThumbSize,
                      padding: const EdgeInsets.all(AppSizes.p4),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : colors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radius8),
                        child: gallery[index].isNotEmpty
                            ? Image.network(
                                gallery[index],
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const _ThumbFallback(),
                              )
                            : const _ThumbFallback(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _buildGalleryUrls(ProductModel product) {
    if (product.imageUrl.isEmpty) {
      return ['', '', ''];
    }
    return [product.imageUrl, product.imageUrl, product.imageUrl];
  }
}

class _HeroFallback extends StatelessWidget {
  const _HeroFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.shopping_bag_outlined,
        size: AppSizes.p48,
        color: context.colors.textHint,
      ),
    );
  }
}

class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.image_outlined,
        size: AppSizes.iconSmall,
        color: context.colors.textHint,
      ),
    );
  }
}
