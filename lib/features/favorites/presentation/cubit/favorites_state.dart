import '../../../home/data/models/product_model.dart';

enum FavoritesStatus { initial, loading, loaded }

class FavoritesState {
  final FavoritesStatus status;
  final List<ProductModel> products;
  final Map<String, int> cartQuantities;
  final String? feedbackMessage;

  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.products = const [],
    this.cartQuantities = const {},
    this.feedbackMessage,
  });

  bool get isLoading => status == FavoritesStatus.loading;

  int get totalCartCount =>
      cartQuantities.values.fold<int>(0, (sum, qty) => sum + qty);

  int cartQuantityFor(String productId) => cartQuantities[productId] ?? 0;

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<ProductModel>? products,
    Map<String, int>? cartQuantities,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      products: products ?? this.products,
      cartQuantities: cartQuantities ?? this.cartQuantities,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
