import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/product_model.dart';

class HomePromoBanner extends StatefulWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel>? onProductTap;
  final VoidCallback? onExploreTap;

  const HomePromoBanner({
    super.key,
    this.products = const [],
    this.onProductTap,
    this.onExploreTap,
  });

  @override
  State<HomePromoBanner> createState() => _HomePromoBannerState();
}

class _HomePromoBannerState extends State<HomePromoBanner> {
  late final PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentIndex = 0;

  List<ProductModel> get _carouselProducts {
    if (widget.products.isEmpty) return const [];
    final discounted = widget.products.where((p) => p.hasDiscount).toList();
    final source = discounted.length >= 2 ? discounted : widget.products;
    return source.take(5).toList();
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  @override
  void didUpdateWidget(covariant HomePromoBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final items = _carouselProducts;
    if (_currentIndex >= items.length && items.isNotEmpty) {
      _currentIndex = 0;
    }
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    final items = _carouselProducts;
    if (items.length <= 1) return;

    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final count = _carouselProducts.length;
      if (count <= 1) return;

      final nextPage = (_currentIndex + 1) % count;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _carouselProducts;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSizes.promoBannerHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: items.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final product = items[index];
              return _ProductCarouselCard(
                product: product,
                onTap: () {
                  if (widget.onProductTap != null) {
                    widget.onProductTap!(product);
                  } else {
                    widget.onExploreTap?.call();
                  }
                },
              );
            },
          ),
        ),
        if (items.length > 1) ...[
          const SizedBox(height: AppSizes.p10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (index) {
              final isActive = index == _currentIndex;
              return GestureDetector(
                onTap: () {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.p4),
                  width: isActive
                      ? AppSizes.carouselDotActiveWidth
                      : AppSizes.carouselDotSize,
                  height: AppSizes.carouselDotSize,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.textHintLight.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _ProductCarouselCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const _ProductCarouselCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.promoBannerGradient,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald800.withValues(alpha: 0.2),
            blurRadius: AppSizes.p12,
            offset: const Offset(0, AppSizes.p4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radius16),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Row(
              children: [
                // Left Product Info & Action
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Badge Row (Discount or Mega Sale + Shop Name)
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p10,
                              vertical: AppSizes.p4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amber400,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusFull,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  size: AppSizes.iconXXS,
                                  color: AppColors.textPrimaryLight,
                                ),
                                const SizedBox(width: AppSizes.p2),
                                Text(
                                  product.hasDiscount
                                      ? '-${product.discountPercentage}% ${AppStrings.offSuffix}'
                                      : AppStrings.megaSaleBadge,
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontMicro,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimaryLight,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSizes.p8),
                          Flexible(
                            child: Text(
                              product.shopName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: AppSizes.fontXXS,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Product Title
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppSizes.fontBody,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          height: 1.2,
                        ),
                      ),

                      // Price & CTA Pill Row
                      Row(
                        children: [
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSubtitle,
                              fontWeight: FontWeight.w800,
                              color: AppColors.amber400,
                            ),
                          ),
                          if (product.formattedStrikePrice != null) ...[
                            const SizedBox(width: AppSizes.p6),
                            Flexible(
                              child: Text(
                                product.formattedStrikePrice!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white70,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: AppColors.white70,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: AppSizes.p10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p10,
                              vertical: AppSizes.p6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppStrings.buyNowLabel,
                                  style: const TextStyle(
                                    fontSize: AppSizes.fontXXS,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: AppSizes.iconTiny,
                                  color: AppColors.white,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.p12),

                // Right Product Thumbnail Image
                Container(
                  width: AppSizes.promoImageSize,
                  height: AppSizes.promoImageSize,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: product.imageUrl.isNotEmpty
                      ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.shopping_bag_outlined,
                            color: AppColors.white70,
                            size: AppSizes.iconMedium,
                          ),
                        )
                      : const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.white70,
                          size: AppSizes.iconMedium,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
