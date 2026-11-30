import '../../../home/data/models/product_model.dart';
import '../../data/models/product_review_model.dart';

class ProductDetailsState {
  final ProductModel product;
  final int quantity;
  final int selectedImageIndex;
  final bool isFavorite;
  final int totalCartCount;
  final bool isSubmittingCart;
  final String? feedbackMessage;
  final bool navigateToCartOnAction;
  final List<ProductReviewModel> reviews;
  final ReviewEligibility reviewEligibility;

  const ProductDetailsState({
    required this.product,
    this.quantity = 1,
    this.selectedImageIndex = 0,
    this.isFavorite = false,
    this.totalCartCount = 0,
    this.isSubmittingCart = false,
    this.feedbackMessage,
    this.navigateToCartOnAction = false,
    this.reviews = const [],
    this.reviewEligibility = ReviewEligibility.notPurchased,
  });

  double get totalPrice => product.price * quantity;

  String get formattedTotalPrice => ProductModel.formatCurrency(totalPrice);

  bool get canDecrement => quantity > 1;

  bool get canIncrement => product.stock > 0 && quantity < product.stock;

  ProductDetailsState copyWith({
    ProductModel? product,
    int? quantity,
    int? selectedImageIndex,
    bool? isFavorite,
    int? totalCartCount,
    bool? isSubmittingCart,
    String? feedbackMessage,
    bool? navigateToCartOnAction,
    List<ProductReviewModel>? reviews,
    ReviewEligibility? reviewEligibility,
    bool clearFeedback = false,
  }) {
    return ProductDetailsState(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedImageIndex: selectedImageIndex ?? this.selectedImageIndex,
      isFavorite: isFavorite ?? this.isFavorite,
      totalCartCount: totalCartCount ?? this.totalCartCount,
      isSubmittingCart: isSubmittingCart ?? this.isSubmittingCart,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      navigateToCartOnAction:
          navigateToCartOnAction ?? this.navigateToCartOnAction,
      reviews: reviews ?? this.reviews,
      reviewEligibility: reviewEligibility ?? this.reviewEligibility,
    );
  }
}
