import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository _cartRepository;
  final HomeRepository _homeRepository;

  CartCubit({
    CartRepository? cartRepository,
    HomeRepository? homeRepository,
  }) : _cartRepository = cartRepository ?? CartRepository(),
       _homeRepository = homeRepository ?? HomeRepository(),
       super(const CartState(status: CartStatus.loading)) {
    loadCart();
  }

  Future<void> loadCart() async {
    emit(state.copyWith(status: CartStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _cartRepository.fetchCartItems(),
      _homeRepository.fetchFavoriteIds(),
    ]);

    if (isClosed) return;

    emit(
      state.copyWith(
        status: CartStatus.loaded,
        items: results[0] as List<CartItemModel>,
        favoriteIds: results[1] as Set<String>,
        clearFeedback: true,
      ),
    );
  }

  void toggleItemSelection(String productId) {
    final updated = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(isSelected: !item.isSelected);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updated, clearFeedback: true));
  }

  void toggleSelectAll() {
    final targetSelected = !state.isAllSelected;
    final updated = state.items
        .map((item) => item.copyWith(isSelected: targetSelected))
        .toList();

    emit(state.copyWith(items: updated, clearFeedback: true));
  }

  Future<void> incrementQuantity(String productId) async {
    CartItemModel? target;
    final updated = state.items.map((item) {
      if (item.product.id == productId) {
        final maxStock = item.product.stock > 0 ? item.product.stock : 99;
        final nextQty = item.quantity < maxStock
            ? item.quantity + 1
            : item.quantity;
        target = item.copyWith(quantity: nextQty);
        return target!;
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updated, clearFeedback: true));
    if (target != null) {
      await _cartRepository.updateQuantity(
        productId: productId,
        quantity: target!.quantity,
      );
    }
  }

  Future<void> decrementQuantity(String productId) async {
    CartItemModel? target;
    bool shouldRemove = false;

    for (final item in state.items) {
      if (item.product.id == productId) {
        if (item.quantity <= 1) {
          shouldRemove = true;
        } else {
          target = item.copyWith(quantity: item.quantity - 1);
        }
        break;
      }
    }

    if (shouldRemove) {
      await removeItem(productId);
      return;
    }

    if (target != null) {
      final updated = state.items
          .map((item) => item.product.id == productId ? target! : item)
          .toList();
      emit(state.copyWith(items: updated, clearFeedback: true));
      await _cartRepository.updateQuantity(
        productId: productId,
        quantity: target.quantity,
      );
    }
  }

  Future<void> removeItem(String productId) async {
    final updated = state.items
        .where((item) => item.product.id != productId)
        .toList();
    emit(state.copyWith(items: updated, clearFeedback: true));
    await _cartRepository.removeCartItem(productId);
  }

  Future<void> clearAll() async {
    if (state.items.isEmpty) return;
    emit(
      state.copyWith(
        items: const [],
        appliedVoucher: '',
        discountAmount: 0.0,
        clearFeedback: true,
      ),
    );
    await _cartRepository.clearCart();
  }

  Future<void> toggleFavorite(String productId) async {
    final updatedFavorites = Set<String>.from(state.favoriteIds);
    final isCurrentlyFavorite = updatedFavorites.contains(productId);
    if (isCurrentlyFavorite) {
      updatedFavorites.remove(productId);
    } else {
      updatedFavorites.add(productId);
    }

    emit(
      state.copyWith(
        favoriteIds: updatedFavorites,
        feedbackMessage: isCurrentlyFavorite
            ? AppStrings.removedFromFavoritesMessage
            : AppStrings.addedToFavoritesMessage,
        isErrorFeedback: false,
      ),
    );

    await _homeRepository.toggleFavorite(
      productId: productId,
      isCurrentlyFavorite: isCurrentlyFavorite,
    );
  }

  void applyVoucher(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code == AppConstants.voucherCodeBazar100) {
      emit(
        state.copyWith(
          appliedVoucher: code,
          discountAmount: AppConstants.voucherBazar100Discount,
          feedbackMessage: AppStrings.couponAppliedMessage,
          isErrorFeedback: false,
        ),
      );
    } else if (code == AppConstants.voucherCodeBazarFree) {
      emit(
        state.copyWith(
          appliedVoucher: code,
          discountAmount: AppConstants.standardDeliveryFee,
          feedbackMessage: AppStrings.couponAppliedMessage,
          isErrorFeedback: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          appliedVoucher: '',
          discountAmount: 0.0,
          feedbackMessage: AppStrings.invalidCouponMessage,
          isErrorFeedback: true,
        ),
      );
    }
  }
}
