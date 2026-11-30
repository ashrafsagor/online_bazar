import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repositories/orders_repository.dart';
import '../models/product_review_model.dart';

class ReviewsRepository {
  static final Map<String, List<ProductReviewModel>> _sessionReviewsByProduct =
      {};
  static final RegExp _uuidPattern = RegExp(r'^[0-9a-fA-F-]{36}$');

  List<ProductReviewModel> _defaultSeedReviews(String productId) {
    final now = DateTime.now();
    return [
      ProductReviewModel(
        id: 'seed-rev-1-$productId',
        productId: productId,
        userId: 'seed-buyer-1',
        reviewerName: AppStrings.sampleReviewerName,
        rating: 5,
        comment: AppStrings.sampleReviewQuote,
        isVerifiedPurchase: true,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      ProductReviewModel(
        id: 'seed-rev-2-$productId',
        productId: productId,
        userId: 'seed-buyer-2',
        reviewerName: 'Nusrat Jahan',
        rating: 5,
        comment:
            'Packaging was neat and delivery arrived right on time. Quality matches the description!',
        isVerifiedPurchase: true,
        createdAt: now.subtract(const Duration(days: 11)),
      ),
    ];
  }

  Future<List<ProductReviewModel>> fetchReviews(String productId) async {
    final sessionList = List<ProductReviewModel>.from(
      _sessionReviewsByProduct[productId] ?? const [],
    );

    if (SupabaseConfig.isInitialized && _uuidPattern.hasMatch(productId)) {
      try {
        final response = await SupabaseConfig.client
            .from('product_reviews')
            .select()
            .eq('product_id', productId)
            .order('created_at', ascending: false);

        final rows = List<Map<String, dynamic>>.from(response as List);
        if (rows.isNotEmpty) {
          final dbReviews = rows.map(ProductReviewModel.fromMap).toList();
          for (final local in sessionList.reversed) {
            if (!dbReviews.any((r) => r.userId == local.userId)) {
              dbReviews.insert(0, local);
            }
          }
          return dbReviews;
        }
      } catch (e) {
        debugPrint('ReviewsRepository.fetchReviews fallback: $e');
      }
    }

    final seeds = _defaultSeedReviews(productId);
    for (final local in sessionList.reversed) {
      seeds.removeWhere((r) => r.userId == local.userId);
      seeds.insert(0, local);
    }
    return seeds;
  }

  /// Checks whether the current customer purchased & received (`delivered`)
  /// this product so only genuine buyers can write reviews.
  Future<ReviewEligibility> checkEligibility({
    required String productId,
    required String productTitle,
  }) async {
    bool foundPendingOrActive = false;
    final cleanTitle = productTitle.trim().toLowerCase();

    bool orderMatchesProduct(OrderModel order) {
      for (final item in order.items) {
        if (productId.isNotEmpty && item.productId == productId) return true;
        if (cleanTitle.isNotEmpty &&
            item.productTitle.trim().toLowerCase() == cleanTitle) {
          return true;
        }
      }
      return false;
    }

    // 1. Check in-memory session orders first
    for (final order in OrdersRepository.sessionOrders) {
      if (!orderMatchesProduct(order)) continue;
      if (order.status == OrderStatus.delivered) {
        return ReviewEligibility.canReview;
      }
      if (order.status != OrderStatus.cancelled) {
        foundPendingOrActive = true;
      }
    }

    // 2. Check live Supabase orders for the signed-in customer
    final user = SupabaseConfig.currentUser;
    if (SupabaseConfig.isInitialized && user != null) {
      try {
        final orders = await OrdersRepository().fetchOrders();
        for (final order in orders) {
          if (!orderMatchesProduct(order)) continue;
          if (order.status == OrderStatus.delivered) {
            return ReviewEligibility.canReview;
          }
          if (order.status != OrderStatus.cancelled) {
            foundPendingOrActive = true;
          }
        }
      } catch (e) {
        debugPrint('ReviewsRepository.checkEligibility error: $e');
      }
    }

    return foundPendingOrActive
        ? ReviewEligibility.orderedPendingDelivery
        : ReviewEligibility.notPurchased;
  }

  Future<ProductReviewModel> submitReview({
    required ProductModel product,
    required int rating,
    required String comment,
  }) async {
    final user = SupabaseConfig.currentUser;
    final userId = user?.id ?? 'local-verified-buyer';

    String reviewerName =
        (user?.userMetadata?[AppConstants.metaFullNameKey] as String?)
            ?.trim() ??
        '';

    if (reviewerName.isEmpty && SupabaseConfig.isInitialized && user != null) {
      try {
        final profile = await SupabaseConfig.client
            .from(AppConstants.profilesTable)
            .select(AppConstants.colFullName)
            .eq(AppConstants.colId, user.id)
            .maybeSingle();
        reviewerName =
            (profile?[AppConstants.colFullName] as String?)?.trim() ?? '';
      } catch (_) {}
    }

    if (reviewerName.isEmpty) {
      reviewerName = user?.email?.split('@').first ?? 'Verified Buyer';
    }

    final clampedRating = rating.clamp(1, 5);
    final trimmedComment = comment.trim();

    ProductReviewModel savedReview = ProductReviewModel(
      id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
      productId: product.id,
      userId: userId,
      reviewerName: reviewerName,
      rating: clampedRating,
      comment: trimmedComment,
      isVerifiedPurchase: true,
      createdAt: DateTime.now(),
    );

    if (SupabaseConfig.isInitialized &&
        user != null &&
        _uuidPattern.hasMatch(product.id)) {
      try {
        final row = await SupabaseConfig.client
            .from('product_reviews')
            .upsert({
              'product_id': product.id,
              'user_id': user.id,
              'reviewer_name': reviewerName,
              'rating': clampedRating,
              'comment': trimmedComment,
              'is_verified_purchase': true,
              'updated_at': DateTime.now().toIso8601String(),
            }, onConflict: 'product_id,user_id')
            .select()
            .single();
        savedReview = ProductReviewModel.fromMap(row);
      } catch (e) {
        debugPrint('ReviewsRepository.submitReview DB fallback: $e');
      }
    }

    final list = List<ProductReviewModel>.from(
      _sessionReviewsByProduct[product.id] ?? const [],
    );
    list.removeWhere((r) => r.userId == userId);
    list.insert(0, savedReview);
    _sessionReviewsByProduct[product.id] = list;

    // Update cached product rating & review count for immediate UI consistency
    final allReviews = await fetchReviews(product.id);
    final avgRating = allReviews.isEmpty
        ? product.rating
        : allReviews.fold<int>(0, (s, r) => s + r.rating) / allReviews.length;
    final updatedCount = product.reviewCount + 1;

    HomeRepository.cachedProductsById[product.id] = ProductModel(
      id: product.id,
      shopId: product.shopId,
      shopName: product.shopName,
      categoryName: product.categoryName,
      title: product.title,
      sku: product.sku,
      description: product.description,
      price: product.price,
      strikePrice: product.strikePrice,
      stock: product.stock,
      unit: product.unit,
      imageUrl: product.imageUrl,
      rating: double.parse(avgRating.toStringAsFixed(1)),
      reviewCount: allReviews.length > updatedCount
          ? allReviews.length
          : updatedCount,
      fastDispatch: product.fastDispatch,
      codAllowed: product.codAllowed,
    );

    return savedReview;
  }
}
