import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../models/cart_item_model.dart';

class CartRepository {
  /// Fetches the current user's cart items and resolves product details cleanly
  /// without relying on PostgREST embedded foreign-key relationship cache.
  Future<List<CartItemModel>> fetchCartItems() async {
    await HomeRepository.waitForPendingCartSync();

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) {
      return _buildFromSessionCache();
    }

    try {
      final cartResponse = await SupabaseConfig.client
          .from(AppConstants.cartItemsTable)
          .select(
            '${AppConstants.colId}, ${AppConstants.colProductId}, ${AppConstants.colQuantity}',
          )
          .eq(AppConstants.colUserId, userId)
          .order(AppConstants.colCreatedAt, ascending: false);

      final cartRows = List<Map<String, dynamic>>.from(cartResponse as List);

      if (cartRows.isEmpty && HomeRepository.sessionCartQuantities.isNotEmpty) {
        return _buildFromSessionCache();
      }

      if (cartRows.isEmpty) {
        return [];
      }

      final productIds = cartRows
          .map((row) => (row[AppConstants.colProductId] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toList();

      final productsById = Map<String, ProductModel>.from(
        HomeRepository.cachedProductsById,
      );

      if (productIds.isNotEmpty) {
        try {
          final productResponse = await SupabaseConfig.client
              .from(AppConstants.productsTable)
              .select()
              .inFilter(AppConstants.colId, productIds);

          final productRows = List<Map<String, dynamic>>.from(
            productResponse as List,
          );
          for (final row in productRows) {
            final product = ProductModel.fromMap(row);
            productsById[product.id] = product;
            HomeRepository.cachedProductsById[product.id] = product;
          }
        } catch (e) {
          debugPrint('CartRepository.fetchProductsByIds error: $e');
        }
      }

      final items = <CartItemModel>[];
      HomeRepository.sessionCartQuantities.clear();

      for (final row in cartRows) {
        final productId = (row[AppConstants.colProductId] ?? '').toString();
        final product = productsById[productId];
        if (product == null) continue;

        final qty = (row[AppConstants.colQuantity] as num?)?.toInt() ?? 1;
        final safeQty = qty > 0 ? qty : 1;
        HomeRepository.sessionCartQuantities[productId] = safeQty;

        items.add(
          CartItemModel(
            id: (row[AppConstants.colId] ?? productId).toString(),
            product: product,
            quantity: safeQty,
          ),
        );
      }

      return items;
    } catch (e) {
      debugPrint('CartRepository.fetchCartItems error: $e');
      return _buildFromSessionCache();
    }
  }

  List<CartItemModel> _buildFromSessionCache() {
    final items = <CartItemModel>[];
    for (final entry in HomeRepository.sessionCartQuantities.entries) {
      final product = HomeRepository.cachedProductsById[entry.key];
      if (product != null && entry.value > 0) {
        items.add(
          CartItemModel(
            id: entry.key,
            product: product,
            quantity: entry.value,
          ),
        );
      }
    }
    return items;
  }

  Future<void> updateQuantity({
    required String productId,
    required int quantity,
  }) async {
    HomeRepository.sessionCartQuantities[productId] = quantity;

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) return;

    try {
      await SupabaseConfig.client
          .from(AppConstants.cartItemsTable)
          .update({AppConstants.colQuantity: quantity})
          .eq(AppConstants.colUserId, userId)
          .eq(AppConstants.colProductId, productId);
    } catch (e) {
      debugPrint('CartRepository.updateQuantity error: $e');
    }
  }

  Future<void> removeCartItem(String productId) async {
    HomeRepository.sessionCartQuantities.remove(productId);

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) return;

    try {
      await SupabaseConfig.client
          .from(AppConstants.cartItemsTable)
          .delete()
          .eq(AppConstants.colUserId, userId)
          .eq(AppConstants.colProductId, productId);
    } catch (e) {
      debugPrint('CartRepository.removeCartItem error: $e');
    }
  }

  Future<void> clearCart() async {
    HomeRepository.sessionCartQuantities.clear();

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) return;

    try {
      await SupabaseConfig.client
          .from(AppConstants.cartItemsTable)
          .delete()
          .eq(AppConstants.colUserId, userId);
    } catch (e) {
      debugPrint('CartRepository.clearCart error: $e');
    }
  }
}
