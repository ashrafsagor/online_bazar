import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/presentation/cubit/home_state.dart';
import '../../data/models/category_model.dart';

enum CategoriesStatus {
  initial,
  loading,
  loaded,
}

class CategoriesState {
  final CategoriesStatus status;
  final List<CategoryModel> categories;
  final List<ProductModel> allProducts;
  final List<ProductModel> filteredProducts;
  final String selectedCategory;
  final String searchQuery;
  final ProductSortOption sortOption;
  final Set<String> favoriteProductIds;
  final Map<String, int> cartQuantities;
  final String? feedbackMessage;

  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const [],
    this.allProducts = const [],
    this.filteredProducts = const [],
    this.selectedCategory = AppConstants.catAllKey,
    this.searchQuery = '',
    this.sortOption = ProductSortOption.popular,
    this.favoriteProductIds = const {},
    this.cartQuantities = const {},
    this.feedbackMessage,
  });

  bool get isLoading => status == CategoriesStatus.loading;

  int get totalCartItems =>
      cartQuantities.values.fold<int>(0, (sum, qty) => sum + qty);

  int get favoriteCount => favoriteProductIds.length;

  bool isFavorite(String productId) => favoriteProductIds.contains(productId);

  int cartQuantityFor(String productId) => cartQuantities[productId] ?? 0;

  int productCountFor(String categoryName) {
    if (categoryName == AppConstants.catAllKey) {
      return allProducts.length;
    }
    final normalized = categoryName.toLowerCase();
    return allProducts
        .where((p) => p.categoryName.toLowerCase() == normalized)
        .length;
  }

  double? minPriceFor(String categoryName) {
    final matching = categoryName == AppConstants.catAllKey
        ? allProducts
        : allProducts.where(
            (p) => p.categoryName.toLowerCase() == categoryName.toLowerCase(),
          );
    if (matching.isEmpty) return null;
    var minPrice = matching.first.price;
    for (final product in matching.skip(1)) {
      if (product.price < minPrice) {
        minPrice = product.price;
      }
    }
    return minPrice;
  }

  List<CategoryModel> get visibleCategories {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return categories;

    final matches = categories
        .where(
          (c) =>
              c.name.toLowerCase().contains(normalizedQuery) ||
              AppStrings.localizedCategory(
                c.name,
              ).toLowerCase().contains(normalizedQuery),
        )
        .toList();
    return matches.isEmpty ? categories : matches;
  }

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<CategoryModel>? categories,
    List<ProductModel>? allProducts,
    List<ProductModel>? filteredProducts,
    String? selectedCategory,
    String? searchQuery,
    ProductSortOption? sortOption,
    Set<String>? favoriteProductIds,
    Map<String, int>? cartQuantities,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      cartQuantities: cartQuantities ?? this.cartQuantities,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
