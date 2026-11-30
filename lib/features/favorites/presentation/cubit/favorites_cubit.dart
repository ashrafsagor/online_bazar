import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final HomeRepository _repository;

  FavoritesCubit({HomeRepository? repository})
    : _repository = repository ?? HomeRepository(),
      super(const FavoritesState(status: FavoritesStatus.loading)) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    emit(state.copyWith(status: FavoritesStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _repository.fetchFavoriteProducts(),
      _repository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    emit(
      state.copyWith(
        status: FavoritesStatus.loaded,
        products: results[0] as List<ProductModel>,
        cartQuantities: results[1] as Map<String, int>,
        clearFeedback: true,
      ),
    );
  }

  Future<void> removeFavorite(ProductModel product) async {
    final updatedProducts = state.products
        .where((item) => item.id != product.id)
        .toList();

    emit(
      state.copyWith(
        products: updatedProducts,
        feedbackMessage: AppStrings.removedFromFavoritesMessage,
      ),
    );

    await _repository.toggleFavorite(
      productId: product.id,
      isCurrentlyFavorite: true,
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
