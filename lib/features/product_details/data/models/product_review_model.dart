enum ReviewEligibility {
  canReview,
  orderedPendingDelivery,
  notPurchased,
}

class ProductReviewModel {
  final String id;
  final String productId;
  final String userId;
  final String reviewerName;
  final int rating;
  final String comment;
  final bool isVerifiedPurchase;
  final DateTime createdAt;

  const ProductReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    this.isVerifiedPurchase = true,
    required this.createdAt,
  });

  factory ProductReviewModel.fromMap(Map<String, dynamic> map) {
    final rawRating = map['rating'];
    final parsedRating = rawRating is int
        ? rawRating
        : (rawRating is num
              ? rawRating.toInt()
              : int.tryParse(rawRating?.toString() ?? '') ?? 5);

    return ProductReviewModel(
      id: (map['id'] ?? '').toString(),
      productId: (map['product_id'] ?? '').toString(),
      userId: (map['user_id'] ?? '').toString(),
      reviewerName:
          (map['reviewer_name'] as String?)?.trim().isNotEmpty == true
          ? (map['reviewer_name'] as String).trim()
          : 'Verified Customer',
      rating: parsedRating.clamp(1, 5),
      comment: (map['comment'] as String?)?.trim() ?? '',
      isVerifiedPurchase: map['is_verified_purchase'] as bool? ?? true,
      createdAt:
          DateTime.tryParse((map['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  String get initials {
    final parts = reviewerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VC';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = createdAt.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}
