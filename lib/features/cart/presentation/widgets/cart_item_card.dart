import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/cart_item_model.dart';

class CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final bool isFavorite;
  final VoidCallback onToggleSelect;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onToggleSelect,
    required this.onIncrement,
    required this.onDecrement,
    required this.onToggleFavorite,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        border: Border.all(
          color: item.isSelected ? colors.primary : colors.border,
          width: item.isSelected ? 1.2 : 1.0,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Shop Row with Selection Checkbox
          Row(
            children: [
              SizedBox(
                width: AppSizes.p24,
                height: AppSizes.p24,
                child: Checkbox(
                  value: item.isSelected,
                  onChanged: (_) => onToggleSelect(),
                  activeColor: AppColors.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius4),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              const Icon(
                Icons.storefront_outlined,
                size: AppSizes.iconXXS,
                color: AppColors.accent,
              ),
              const SizedBox(width: AppSizes.p4),
              Expanded(
                child: Text(
                  product.shopName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w700,
                    color: colors.textHeading,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                size: AppSizes.iconXXS,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),

          // Product Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 80x80 Product Image
              Container(
                width: AppSizes.cartThumbSize,
                height: AppSizes.cartThumbSize,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSizes.radius8),
                  border: Border.all(color: colors.surfaceMuted),
                ),
                clipBehavior: Clip.antiAlias,
                child: product.imageUrl.isNotEmpty
                    ? Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _CartImageFallback(),
                      )
                    : const _CartImageFallback(),
              ),
              const SizedBox(width: AppSizes.p12),

              // Product Info & Controls
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppSizes.fontCaption,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          item.formattedLineTotal,
                          style: TextStyle(
                            fontSize: AppSizes.fontSmall,
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                        if (item.quantity > 1) ...[
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            '(${product.formattedPrice} × ${item.quantity})',
                            style: TextStyle(
                              fontSize: AppSizes.fontXXS,
                              color: colors.textSecondary,
                            ),
                          ),
                        ] else if (product.formattedStrikePrice != null) ...[
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            product.formattedStrikePrice!,
                            style: TextStyle(
                              fontSize: AppSizes.fontCaption,
                              color: colors.textHint,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p6,
                              vertical: AppSizes.p2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.amberSoftBg,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius4,
                              ),
                            ),
                            child: Text(
                              '-${product.discountPercentage}%',
                              style: TextStyle(
                                fontSize: AppSizes.fontMicro,
                                fontWeight: FontWeight.w700,
                                color: colors.amberText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSizes.p10),

                    // Stepper & Wishlist/Delete Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSizes.p2),
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radius8,
                            ),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _MiniQtyButton(
                                label: '–',
                                onTap: onDecrement,
                              ),
                              SizedBox(
                                width: AppSizes.p24,
                                child: Text(
                                  item.quantity.toString(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontCaption,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textHeading,
                                  ),
                                ),
                              ),
                              _MiniQtyButton(
                                label: '+',
                                onTap: onIncrement,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: onToggleFavorite,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius8,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSizes.p6),
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: AppSizes.iconXS,
                                  color: isFavorite
                                      ? AppColors.rose500
                                      : colors.textHint,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: onRemove,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius8,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSizes.p6),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: AppSizes.iconXS,
                                  color: colors.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniQtyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MiniQtyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(AppSizes.radius6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius6),
        child: SizedBox(
          width: AppSizes.cartMiniQtySize,
          height: AppSizes.cartMiniQtySize,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.fontCaption,
                fontWeight: FontWeight.w800,
                color: colors.textBody,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartImageFallback extends StatelessWidget {
  const _CartImageFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.shopping_bag_outlined,
        size: AppSizes.iconMedium,
        color: context.colors.textHint,
      ),
    );
  }
}
