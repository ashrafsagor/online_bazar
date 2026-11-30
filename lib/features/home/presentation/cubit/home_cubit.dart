import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/home_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _repository;

  HomeCubit({HomeRepository? repository})
    : _repository = repository ?? HomeRepository(),
      super(const HomeState(status: HomeStatus.loading)) {
    loadMarketplaceData();
  }

  Future<void> loadMarketplaceData() async {
    emit(state.copyWith(status: HomeStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _repository.fetchProducts(),
      _repository.fetchFavoriteIds(),
      _repository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    final products = results[0] as List<ProductModel>;
    final favoriteIds = results[1] as Set<String>;
    final cartMap = results[2] as Map<String, int>;

    final filtered = applyProductFilters(
      products: products,
      category: state.selectedCategory,
      query: state.searchQuery,
      sortOption: state.sortOption,
      maxPrice: state.maxPriceFilter,
      onlyDiscounted: state.onlyDiscounted,
      onlyInStock: state.onlyInStock,
    );

    emit(
      state.copyWith(
        status: HomeStatus.loaded,
        allProducts: products,
        filteredProducts: filtered,
        favoriteProductIds: favoriteIds,
        cartQuantities: cartMap,
        clearFeedback: true,
      ),
    );
  }

  /// Refreshes favorites and cart counts silently after returning from sub-screens.
  Future<void> syncUserActivity() async {
    final results = await Future.wait([
      _repository.fetchFavoriteIds(),
      _repository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    emit(
      state.copyWith(
        favoriteProductIds: results[0] as Set<String>,
        cartQuantities: results[1] as Map<String, int>,
        clearFeedback: true,
      ),
    );
  }

  void selectCategory(String category) {
    final filtered = applyProductFilters(
      products: state.allProducts,
      category: category,
      query: state.searchQuery,
      sortOption: state.sortOption,
      maxPrice: state.maxPriceFilter,
      onlyDiscounted: state.onlyDiscounted,
      onlyInStock: state.onlyInStock,
    );
    emit(
      state.copyWith(
        selectedCategory: category,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void updateSearchQuery(String query) {
    final filtered = applyProductFilters(
      products: state.allProducts,
      category: state.selectedCategory,
      query: query,
      sortOption: state.sortOption,
      maxPrice: state.maxPriceFilter,
      onlyDiscounted: state.onlyDiscounted,
      onlyInStock: state.onlyInStock,
    );
    emit(
      state.copyWith(
        searchQuery: query,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void cycleSortOption() {
    final options = ProductSortOption.values;
    final nextIndex = (options.indexOf(state.sortOption) + 1) % options.length;
    final nextSort = options[nextIndex];
    final filtered = applyProductFilters(
      products: state.allProducts,
      category: state.selectedCategory,
      query: state.searchQuery,
      sortOption: nextSort,
      maxPrice: state.maxPriceFilter,
      onlyDiscounted: state.onlyDiscounted,
      onlyInStock: state.onlyInStock,
    );
    emit(
      state.copyWith(
        sortOption: nextSort,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void applyFilterOptions({
    required String category,
    required ProductSortOption sortOption,
    double? maxPrice,
    bool onlyDiscounted = false,
    bool onlyInStock = false,
  }) {
    final filtered = applyProductFilters(
      products: state.allProducts,
      category: category,
      query: state.searchQuery,
      sortOption: sortOption,
      maxPrice: maxPrice,
      onlyDiscounted: onlyDiscounted,
      onlyInStock: onlyInStock,
    );
    emit(
      state.copyWith(
        selectedCategory: category,
        sortOption: sortOption,
        maxPriceFilter: maxPrice,
        clearMaxPrice: maxPrice == null,
        onlyDiscounted: onlyDiscounted,
        onlyInStock: onlyInStock,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void resetFilters() {
    final filtered = applyProductFilters(
      products: state.allProducts,
      category: AppConstants.catAllKey,
      query: '',
      sortOption: ProductSortOption.popular,
    );
    emit(
      state.copyWith(
        selectedCategory: AppConstants.catAllKey,
        searchQuery: '',
        sortOption: ProductSortOption.popular,
        clearMaxPrice: true,
        onlyDiscounted: false,
        onlyInStock: false,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final currentFavorites = Set<String>.from(state.favoriteProductIds);
    final isCurrentlyFavorite = currentFavorites.contains(product.id);

    if (isCurrentlyFavorite) {
      currentFavorites.remove(product.id);
    } else {
      currentFavorites.add(product.id);
    }

    emit(
      state.copyWith(
        favoriteProductIds: currentFavorites,
        feedbackMessage: isCurrentlyFavorite
            ? AppStrings.removedFromFavoritesMessage
            : AppStrings.addedToFavoritesMessage,
      ),
    );

    await _repository.toggleFavorite(
      productId: product.id,
      isCurrentlyFavorite: isCurrentlyFavorite,
    );
  }

  Future<void> addToCart(ProductModel product) async {
    final updatedCart = Map<String, int>.from(state.cartQuantities);
    final newQuantity = (updatedCart[product.id] ?? 0) + 1;
    updatedCart[product.id] = newQuantity;

    emit(
      state.copyWith(
        cartQuantities: updatedCart,
        feedbackMessage: '${product.title} ${AppStrings.addedToCartMessage}',
      ),
    );

    await _repository.upsertCartItem(
      productId: product.id,
      quantity: newQuantity,
    );
  }

  void selectBottomNav(int index) {
    emit(state.copyWith(selectedNavIndex: index, clearFeedback: true));
  }

  static List<ProductModel> applyProductFilters({
    required List<ProductModel> products,
    required String category,
    required String query,
    required ProductSortOption sortOption,
    double? maxPrice,
    bool onlyDiscounted = false,
    bool onlyInStock = false,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    final filtered = products.where((product) {
      final matchesCategory =
          category == AppConstants.catAllKey ||
          product.categoryName.toLowerCase() == category.toLowerCase();

      final matchesQuery =
          normalizedQuery.isEmpty ||
          product.title.toLowerCase().contains(normalizedQuery) ||
          product.shopName.toLowerCase().contains(normalizedQuery) ||
          product.categoryName.toLowerCase().contains(normalizedQuery);

      final matchesPrice = maxPrice == null || product.price <= maxPrice;
      final matchesDiscount = !onlyDiscounted || product.hasDiscount;
      final matchesStock = !onlyInStock || product.stock > 0;

      return matchesCategory &&
          matchesQuery &&
          matchesPrice &&
          matchesDiscount &&
          matchesStock;
    }).toList();

    switch (sortOption) {
      case ProductSortOption.popular:
        filtered.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    return filtered;
  }
}
