import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../home/presentation/cubit/home_state.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/categories_repository.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;

  CategoriesCubit({
    CategoriesRepository? repository,
    String? initialCategory,
  }) : _repository = repository ?? CategoriesRepository(),
       super(
         CategoriesState(
           status: CategoriesStatus.loading,
           selectedCategory: initialCategory ?? AppConstants.catAllKey,
         ),
       ) {
    loadCategoriesData();
  }

  Future<void> loadCategoriesData() async {
    emit(state.copyWith(status: CategoriesStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _repository.fetchCategories(),
      _repository.fetchProducts(),
      _repository.fetchFavoriteIds(),
      _repository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    final categories = results[0] as List<CategoryModel>;
    final products = results[1] as List<ProductModel>;
    final favoriteIds = results[2] as Set<String>;
    final cartMap = results[3] as Map<String, int>;

    final filtered = HomeCubit.applyProductFilters(
      products: products,
      category: state.selectedCategory,
      query: state.searchQuery,
      sortOption: state.sortOption,
    );

    emit(
      state.copyWith(
        status: CategoriesStatus.loaded,
        categories: categories,
        allProducts: products,
        filteredProducts: filtered,
        favoriteProductIds: favoriteIds,
        cartQuantities: cartMap,
        clearFeedback: true,
      ),
    );
  }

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

  void selectCategory(String categoryName) {
    final filtered = HomeCubit.applyProductFilters(
      products: state.allProducts,
      category: categoryName,
      query: state.searchQuery,
      sortOption: state.sortOption,
    );

    emit(
      state.copyWith(
        selectedCategory: categoryName,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void updateSearchQuery(String query) {
    final filtered = HomeCubit.applyProductFilters(
      products: state.allProducts,
      category: state.selectedCategory,
      query: query,
      sortOption: state.sortOption,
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
    final filtered = HomeCubit.applyProductFilters(
      products: state.allProducts,
      category: state.selectedCategory,
      query: state.searchQuery,
      sortOption: nextSort,
    );

    emit(
      state.copyWith(
        sortOption: nextSort,
        filteredProducts: filtered,
        clearFeedback: true,
      ),
    );
  }

  void resetFilters() {
    final filtered = HomeCubit.applyProductFilters(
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
}
