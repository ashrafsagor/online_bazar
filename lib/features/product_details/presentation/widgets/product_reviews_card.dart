import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/product_review_model.dart';
import 'product_reviews_sheets.dart';

class ProductReviewsCard extends StatelessWidget {
  final int reviewCount;
  final List<ProductReviewModel> reviews;
  final ReviewEligibility eligibility;
  final VoidCallback? onViewAllTap;
  final VoidCallback? onWriteReviewTap;

  const ProductReviewsCard({
    super.key,
    required this.reviewCount,
    this.reviews = const [],
    this.eligibility = ReviewEligibility.notPurchased,
    this.onViewAllTap,
    this.onWriteReviewTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final previewList = reviews.take(2).toList();
    final effectiveCount = reviews.length > reviewCount
        ? reviews.length
        : reviewCount;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    AppStrings.customerReviewsTitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSizes.p6),
                  Text(
                    '($effectiveCount)',
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w500,
                      color: colors.textHint,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onViewAllTap,
                borderRadius: BorderRadius.circular(AppSizes.radius8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p4,
                    vertical: AppSizes.p2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.viewAllLabel,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w600,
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
          const SizedBox(height: AppSizes.p12),

          if (previewList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.p12),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
              ),
              child: Text(
                'No customer reviews yet.',
                style: TextStyle(
                  fontSize: AppSizes.fontCaption,
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < previewList.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSizes.p8),
                  ReviewItemTile(review: previewList[i]),
                ],
              ],
            ),

          const SizedBox(height: AppSizes.p12),

          // Verified Buyer Post-Delivery Review Action / Policy Notice
          if (eligibility == ReviewEligibility.canReview)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onWriteReviewTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primaryText,
                  side: BorderSide(color: colors.primary),
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.p10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius12),
                  ),
                ),
                icon: const Icon(Icons.rate_review_outlined, size: 17),
                label: const Text(
                  'Write a Verified Review',
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p12,
                vertical: AppSizes.p10,
              ),
              decoration: BoxDecoration(
                color: eligibility == ReviewEligibility.orderedPendingDelivery
                    ? colors.amberSoftBg
                    : colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppSizes.radius12),
                border: Border.all(
                  color: eligibility == ReviewEligibility.orderedPendingDelivery
                      ? colors.amberPillBg
                      : colors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    eligibility == ReviewEligibility.orderedPendingDelivery
                        ? Icons.local_shipping_outlined
                        : Icons.verified_outlined,
                    size: 16,
                    color:
                        eligibility == ReviewEligibility.orderedPendingDelivery
                        ? AppColors.secondaryDark
                        : colors.primary,
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Expanded(
                    child: Text(
                      eligibility == ReviewEligibility.orderedPendingDelivery
                          ? 'Your order is on the way! Review unlocks as soon as this product is delivered.'
                          : 'Verified Buyer Policy: Purchase & receive this product to write a review.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXXS,
                        fontWeight: FontWeight.w600,
                        color:
                            eligibility ==
                                ReviewEligibility.orderedPendingDelivery
                            ? colors.amberText
                            : colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
