import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

class ProductSellerCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onVisitStoreTap;

  const ProductSellerCard({
    super.key,
    required this.product,
    this.onVisitStoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: AppSizes.detailsShopAvatarSize,
                  height: AppSizes.detailsShopAvatarSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primarySoftBorder,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    product.shopInitials,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              product.shopName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppSizes.fontSmall,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.p4),
                          const Icon(
                            Icons.verified_rounded,
                            size: AppSizes.p16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p2),
                      Text(
                        AppStrings.officialPartnerStore,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          color: colors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onVisitStoreTap,
            borderRadius: BorderRadius.circular(AppSizes.radius8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p6,
                vertical: AppSizes.p4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.visitStoreLabel,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: AppSizes.p16,
                    color: colors.primaryText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
