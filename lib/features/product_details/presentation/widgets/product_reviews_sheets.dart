import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/product_review_model.dart';

class AllReviewsBottomSheet extends StatelessWidget {
  final double averageRating;
  final int totalReviewCount;
  final List<ProductReviewModel> reviews;
  final ReviewEligibility eligibility;
  final VoidCallback onWriteReviewTap;

  const AllReviewsBottomSheet({
    super.key,
    required this.averageRating,
    required this.totalReviewCount,
    required this.reviews,
    required this.eligibility,
    required this.onWriteReviewTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radius24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSizes.p10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p16,
                AppSizes.p14,
                AppSizes.p16,
                AppSizes.p12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        AppStrings.customerReviewsTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontBody,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.amberSoftBg,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusFull,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${averageRating.toStringAsFixed(1)} ($totalReviewCount)',
                              style: TextStyle(
                                fontSize: AppSizes.fontXXS,
                                fontWeight: FontWeight.w700,
                                color: colors.amberText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: colors.textHint),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSizes.p16),
                shrinkWrap: true,
                itemCount: reviews.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSizes.p12),
                itemBuilder: (context, index) {
                  final review = reviews[index];
                  return ReviewItemTile(review: review);
                },
              ),
            ),
            if (eligibility == ReviewEligibility.canReview)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p16,
                  AppSizes.p8,
                  AppSizes.p16,
                  AppSizes.p16,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onWriteReviewTap();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.p12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                      ),
                    ),
                    icon: const Icon(Icons.rate_review_outlined, size: 18),
                    label: const Text(
                      'Write a Verified Review',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WriteReviewBottomSheet extends StatefulWidget {
  final String productTitle;
  final int initialRating;
  final String initialComment;
  final Future<void> Function(int rating, String comment) onSubmit;

  const WriteReviewBottomSheet({
    super.key,
    required this.productTitle,
    this.initialRating = 5,
    this.initialComment = '',
    required this.onSubmit,
  });

  @override
  State<WriteReviewBottomSheet> createState() => _WriteReviewBottomSheetState();
}

class _WriteReviewBottomSheetState extends State<WriteReviewBottomSheet> {
  static const List<String> _quickTags = [
    'Authentic Quality',
    'Fast Delivery',
    'Great Packaging',
    'Worth the Price',
  ];

  late int _rating;
  late final TextEditingController _commentController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating.clamp(1, 5);
    _commentController = TextEditingController(text: widget.initialComment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _appendTag(String tag) {
    final current = _commentController.text.trim();
    if (current.toLowerCase().contains(tag.toLowerCase())) return;
    _commentController.text = current.isEmpty ? '$tag. ' : '$current $tag.';
    _commentController.selection = TextSelection.fromPosition(
      TextPosition(offset: _commentController.text.length),
    );
    setState(() {});
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    setState(() => _isSubmitting = true);
    await widget.onSubmit(_rating, comment);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSizes.radius24),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.p20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p16),
                Text(
                  'Rate & Review Product',
                  style: TextStyle(
                    fontSize: AppSizes.fontSubtitle,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.productTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontCaption,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.p16),

                // Interactive Star Picker
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    final selected = starValue <= _rating;
                    return IconButton(
                      onPressed: () => setState(() => _rating = starValue),
                      iconSize: 36,
                      icon: Icon(
                        selected
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: selected
                            ? AppColors.secondary
                            : colors.textHint,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: AppSizes.p8),

                // Quick Feedback Chips
                Wrap(
                  spacing: AppSizes.p8,
                  runSpacing: AppSizes.p8,
                  children: _quickTags.map((tag) {
                    return ActionChip(
                      label: Text(
                        tag,
                        style: TextStyle(
                          fontSize: AppSizes.fontXXS,
                          fontWeight: FontWeight.w600,
                          color: colors.primaryText,
                        ),
                      ),
                      backgroundColor: colors.primarySoftBg,
                      side: BorderSide(color: colors.primarySoftBorder),
                      onPressed: () => _appendTag(tag),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.p14),

                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Share your honest experience with product quality, packaging, and delivery...',
                    hintStyle: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      color: colors.textHint,
                    ),
                    filled: true,
                    fillColor: colors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radius12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _commentController.text.trim().isEmpty || _isSubmitting
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.p14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Text(
                            'Submit Verified Review',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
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

class ReviewItemTile extends StatelessWidget {
  final ProductReviewModel review;

  const ReviewItemTile({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        border: Border.all(color: colors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primarySoftBg,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        review.initials,
                        style: TextStyle(
                          fontSize: AppSizes.fontMicro,
                          fontWeight: FontWeight.w800,
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.p8),
                    Flexible(
                      child: Text(
                        review.reviewerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: colors.textHeading,
                        ),
                      ),
                    ),
                    if (review.isVerifiedPurchase) ...[
                      const SizedBox(width: AppSizes.p6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p6,
                          vertical: AppSizes.p2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primarySoftBg,
                          borderRadius: BorderRadius.circular(AppSizes.radius4),
                        ),
                        child: Text(
                          AppStrings.verifiedBuyerBadge,
                          style: TextStyle(
                            fontSize: AppSizes.fontMicro,
                            fontWeight: FontWeight.w600,
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (idx) => Icon(
                    idx < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: AppSizes.iconXXS,
                    color: idx < review.rating
                        ? AppColors.secondary
                        : colors.textHint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p6),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: colors.textBody,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            review.formattedDate,
            style: TextStyle(
              fontSize: AppSizes.fontMicro,
              color: colors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
