import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/models/product_model.dart';

enum HomeStatus {
  initial,
  loading,
  loaded,
}

enum ProductSortOption {
  popular,
  priceLowToHigh,
  priceHighToLow;

  String get label {
    switch (this) {
      case ProductSortOption.popular:
        return AppStrings.sortPopular;
      case ProductSortOption.priceLowToHigh:
        return AppStrings.sortPriceLowHigh;
      case ProductSortOption.priceHighToLow:
        return AppStrings.sortPriceHighLow;
    }
  }
}

class HomeState {
  final HomeStatus status;
  final List<ProductModel> allProducts;
  final List<ProductModel> filteredProducts;
  final String selectedCategory;
  final String searchQuery;
  final ProductSortOption sortOption;
  final double? maxPriceFilter;
  final bool onlyDiscounted;
  final bool onlyInStock;
  final Set<String> favoriteProductIds;
  final Map<String, int> cartQuantities;
  final int selectedNavIndex;
  final String? feedbackMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.allProducts = const [],
    this.filteredProducts = const [],
    this.selectedCategory = AppConstants.catAllKey,
    this.searchQuery = '',
    this.sortOption = ProductSortOption.popular,
    this.maxPriceFilter,
    this.onlyDiscounted = false,
    this.onlyInStock = false,
    this.favoriteProductIds = const {},
    this.cartQuantities = const {},
    this.selectedNavIndex = 0,
    this.feedbackMessage,
  });

  bool get isLoading => status == HomeStatus.loading;

  bool get hasActiveFilters =>
      selectedCategory != AppConstants.catAllKey ||
      sortOption != ProductSortOption.popular ||
      maxPriceFilter != null ||
      onlyDiscounted ||
      onlyInStock;

  double get highestProductPrice {
    if (allProducts.isEmpty) return 5000.0;
    var maxVal = 0.0;
    for (final p in allProducts) {
      if (p.price > maxVal) maxVal = p.price;
    }
    return maxVal <= 0 ? 5000.0 : maxVal;
  }

  int get totalCartItems =>
      cartQuantities.values.fold<int>(0, (sum, qty) => sum + qty);

  bool isFavorite(String productId) => favoriteProductIds.contains(productId);

  int cartQuantityFor(String productId) => cartQuantities[productId] ?? 0;

  HomeState copyWith({
    HomeStatus? status,
    List<ProductModel>? allProducts,
    List<ProductModel>? filteredProducts,
    String? selectedCategory,
    String? searchQuery,
    ProductSortOption? sortOption,
    double? maxPriceFilter,
    bool clearMaxPrice = false,
    bool? onlyDiscounted,
    bool? onlyInStock,
    Set<String>? favoriteProductIds,
    Map<String, int>? cartQuantities,
    int? selectedNavIndex,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      maxPriceFilter:
          clearMaxPrice ? null : (maxPriceFilter ?? this.maxPriceFilter),
      onlyDiscounted: onlyDiscounted ?? this.onlyDiscounted,
      onlyInStock: onlyInStock ?? this.onlyInStock,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      cartQuantities: cartQuantities ?? this.cartQuantities,
      selectedNavIndex: selectedNavIndex ?? this.selectedNavIndex,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
