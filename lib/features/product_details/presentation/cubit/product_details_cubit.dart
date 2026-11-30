import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../data/models/product_review_model.dart';
import '../../data/repositories/reviews_repository.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final HomeRepository _repository;
  final ReviewsRepository _reviewsRepository;

  ProductDetailsCubit({
    required ProductModel product,
    bool initialIsFavorite = false,
    int initialCartCount = 0,
    HomeRepository? repository,
    ReviewsRepository? reviewsRepository,
  }) : _repository = repository ?? HomeRepository(),
       _reviewsRepository = reviewsRepository ?? ReviewsRepository(),
       super(
         ProductDetailsState(
           product: product,
           isFavorite: initialIsFavorite,
           totalCartCount: initialCartCount,
           quantity: product.stock > 0 ? 1 : 0,
         ),
       ) {
    syncLatestStatus();
  }

  Future<void> syncLatestStatus() async {
    final results = await Future.wait<dynamic>([
      _repository.fetchFavoriteIds(),
      _repository.fetchCartQuantities(),
      _reviewsRepository.fetchReviews(state.product.id),
      _reviewsRepository.checkEligibility(
        productId: state.product.id,
        productTitle: state.product.title,
      ),
    ]);
    if (isClosed) return;

    final favorites = results[0] as Set<String>;
    final cartMap = results[1] as Map<String, int>;
    final reviews = results[2] as List<ProductReviewModel>;
    final eligibility = results[3] as ReviewEligibility;
    final totalCart = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);

    final cachedProduct =
        HomeRepository.cachedProductsById[state.product.id] ?? state.product;

    emit(
      state.copyWith(
        product: cachedProduct,
        isFavorite: favorites.contains(state.product.id),
        totalCartCount: totalCart,
        reviews: reviews,
        reviewEligibility: eligibility,
        clearFeedback: true,
      ),
    );
  }

  void selectImage(int index) {
    emit(state.copyWith(selectedImageIndex: index, clearFeedback: true));
  }

  void incrementQuantity() {
    if (!state.canIncrement) return;
    emit(state.copyWith(quantity: state.quantity + 1, clearFeedback: true));
  }

  void decrementQuantity() {
    if (!state.canDecrement) return;
    emit(state.copyWith(quantity: state.quantity - 1, clearFeedback: true));
  }

  Future<void> toggleFavorite() async {
    final wasFavorite = state.isFavorite;
    emit(
      state.copyWith(
        isFavorite: !wasFavorite,
        feedbackMessage: wasFavorite
            ? AppStrings.removedFromFavoritesMessage
            : AppStrings.addedToFavoritesMessage,
      ),
    );

    await _repository.toggleFavorite(
      productId: state.product.id,
      isCurrentlyFavorite: wasFavorite,
    );
  }

  Future<void> addToCart({bool buyNow = false}) async {
    if (state.isSubmittingCart || state.quantity <= 0) return;

    emit(
      state.copyWith(
        isSubmittingCart: true,
        navigateToCartOnAction: false,
        clearFeedback: true,
      ),
    );

    final newTotal = await _repository.addQuantityToCart(
      productId: state.product.id,
      quantityToAdd: state.quantity,
      maxStock: state.product.stock,
    );

    if (isClosed) return;

    emit(
      state.copyWith(
        isSubmittingCart: false,
        totalCartCount: newTotal > 0
            ? newTotal
            : state.totalCartCount + state.quantity,
        feedbackMessage: buyNow
            ? AppStrings.checkoutNextStepMessage
            : AppStrings.addedToCartSuccess,
        navigateToCartOnAction: buyNow,
      ),
    );
  }

  Future<void> submitCustomerReview({
    required int rating,
    required String comment,
  }) async {
    await _reviewsRepository.submitReview(
      product: state.product,
      rating: rating,
      comment: comment,
    );
    if (isClosed) return;

    final updatedReviews = await _reviewsRepository.fetchReviews(
      state.product.id,
    );
    if (isClosed) return;

    final updatedProduct =
        HomeRepository.cachedProductsById[state.product.id] ?? state.product;

    emit(
      state.copyWith(
        product: updatedProduct,
        reviews: updatedReviews,
        feedbackMessage: 'Thank you! Your verified review has been published.',
      ),
    );
  }
}
