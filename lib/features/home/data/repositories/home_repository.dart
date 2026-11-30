import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/product_model.dart';

class HomeRepository {
  static Future<void>? _pendingCartSync;
  static Future<void>? _pendingFavoriteSync;
  static final Map<String, ProductModel> cachedProductsById = {
    for (final p in ProductModel.fallbackProducts) p.id: p,
  };
  static final Map<String, int> sessionCartQuantities = {};
  static final Set<String> sessionFavoriteIds = {};

  static Future<void> waitForPendingCartSync() async {
    if (_pendingCartSync != null) {
      try {
        await _pendingCartSync;
      } catch (_) {}
    }
  }

  static Future<void> waitForPendingFavoriteSync() async {
    if (_pendingFavoriteSync != null) {
      try {
        await _pendingFavoriteSync;
      } catch (_) {}
    }
  }

  /// Ensures a row exists in `public.profiles` for the authenticated user so
  /// foreign-key inserts (`cart_items`, `favorites`, `orders`) never fail.
  Future<void> _ensureProfileExists() async {
    final user = SupabaseConfig.currentUser;
    if (!SupabaseConfig.isInitialized || user == null) return;

    try {
      final existing = await SupabaseConfig.client
          .from(AppConstants.profilesTable)
          .select(AppConstants.colId)
          .eq(AppConstants.colId, user.id)
          .maybeSingle();

      if (existing != null) return;

      final fullName =
          (user.userMetadata?[AppConstants.metaFullNameKey] as String?) ??
          (user.email?.split('@').first ?? AppConstants.appName);
      final role =
          (user.userMetadata?[AppConstants.metaRoleKey] as String?) ??
          'customer';

      await SupabaseConfig.client.from(AppConstants.profilesTable).upsert({
        AppConstants.colId: user.id,
        AppConstants.colEmail: user.email ?? '',
        AppConstants.colFullName: fullName,
        'role': role == 'seller' ? 'seller' : 'customer',
      });
    } catch (e) {
      debugPrint('HomeRepository._ensureProfileExists error: $e');
    }
  }

  /// Fetches all active products from Supabase `products` table.
  /// Falls back to `ProductModel.fallbackProducts` if offline or empty.
  Future<List<ProductModel>> fetchProducts() async {
    if (!SupabaseConfig.isInitialized) {
      return ProductModel.fallbackProducts;
    }

    try {
      final response = await SupabaseConfig.client
          .from(AppConstants.productsTable)
          .select()
          .eq(AppConstants.colIsActive, true)
          .order(AppConstants.colCreatedAt, ascending: false);

      final rows = List<Map<String, dynamic>>.from(response as List);
      if (rows.isEmpty) {
        return ProductModel.fallbackProducts;
      }
      final products = rows.map(ProductModel.fromMap).toList();
      for (final product in products) {
        cachedProductsById[product.id] = product;
      }
      return products;
    } catch (e) {
      debugPrint('HomeRepository.fetchProducts error: $e');
      return ProductModel.fallbackProducts;
    }
  }

  /// Fetches the current user's favorite product IDs from Supabase `favorites`.
  Future<Set<String>> fetchFavoriteIds() async {
    await waitForPendingFavoriteSync();

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) {
      return Set<String>.from(sessionFavoriteIds);
    }

    try {
      final response = await SupabaseConfig.client
          .from(AppConstants.favoritesTable)
          .select(AppConstants.colProductId)
          .eq(AppConstants.colUserId, userId);

      final rows = List<Map<String, dynamic>>.from(response as List);
      final ids = rows
          .map((row) => (row[AppConstants.colProductId] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toSet();

      if (ids.isEmpty && sessionFavoriteIds.isNotEmpty) {
        return Set<String>.from(sessionFavoriteIds);
      }

      sessionFavoriteIds
        ..clear()
        ..addAll(ids);
      return ids;
    } catch (e) {
      debugPrint('HomeRepository.fetchFavoriteIds error: $e');
      return Set<String>.from(sessionFavoriteIds);
    }
  }

  /// Toggles favorite status in Supabase `favorites` table.
  Future<void> toggleFavorite({
    required String productId,
    required bool isCurrentlyFavorite,
  }) {
    if (isCurrentlyFavorite) {
      sessionFavoriteIds.remove(productId);
    } else {
      sessionFavoriteIds.add(productId);
    }

    final Future<void> task = _performToggleFavorite(
      productId: productId,
      isCurrentlyFavorite: isCurrentlyFavorite,
    );
    _pendingFavoriteSync = task;
    return task.whenComplete(() {
      if (identical(_pendingFavoriteSync, task)) {
        _pendingFavoriteSync = null;
      }
    });
  }

  Future<void> _performToggleFavorite({
    required String productId,
    required bool isCurrentlyFavorite,
  }) async {
    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) return;

    try {
      await _ensureProfileExists();
      if (isCurrentlyFavorite) {
        await SupabaseConfig.client
            .from(AppConstants.favoritesTable)
            .delete()
            .eq(AppConstants.colUserId, userId)
            .eq(AppConstants.colProductId, productId);
      } else {
        await SupabaseConfig.client.from(AppConstants.favoritesTable).upsert(
          {
            AppConstants.colUserId: userId,
            AppConstants.colProductId: productId,
          },
          onConflict: '${AppConstants.colUserId},${AppConstants.colProductId}',
        );
      }
    } catch (e) {
      debugPrint('HomeRepository.toggleFavorite error: $e');
    }
  }

  /// Fetches full `ProductModel` list for all favorited items.
  Future<List<ProductModel>> fetchFavoriteProducts() async {
    final favoriteIds = await fetchFavoriteIds();
    if (favoriteIds.isEmpty) return [];

    if (SupabaseConfig.isInitialized) {
      try {
        final response = await SupabaseConfig.client
            .from(AppConstants.productsTable)
            .select()
            .inFilter(AppConstants.colId, favoriteIds.toList());

        final rows = List<Map<String, dynamic>>.from(response as List);
        for (final row in rows) {
          final product = ProductModel.fromMap(row);
          cachedProductsById[product.id] = product;
        }
      } catch (e) {
        debugPrint('HomeRepository.fetchFavoriteProducts error: $e');
      }
    }

    return favoriteIds
        .map((id) => cachedProductsById[id])
        .whereType<ProductModel>()
        .toList();
  }

  /// Fetches the current user's cart items (`product_id -> quantity`).
  Future<Map<String, int>> fetchCartQuantities() async {
    await waitForPendingCartSync();

    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) {
      return Map<String, int>.from(sessionCartQuantities);
    }

    try {
      final response = await SupabaseConfig.client
          .from(AppConstants.cartItemsTable)
          .select('${AppConstants.colProductId}, ${AppConstants.colQuantity}')
          .eq(AppConstants.colUserId, userId);

      final rows = List<Map<String, dynamic>>.from(response as List);
      final map = <String, int>{};
      for (final row in rows) {
        final productId = (row[AppConstants.colProductId] ?? '').toString();
        final qty = (row[AppConstants.colQuantity] as num?)?.toInt() ?? 1;
        if (productId.isNotEmpty && qty > 0) {
          map[productId] = qty;
        }
      }
      sessionCartQuantities
        ..clear()
        ..addAll(map);
      return map;
    } catch (e) {
      debugPrint('HomeRepository.fetchCartQuantities error: $e');
      return Map<String, int>.from(sessionCartQuantities);
    }
  }

  /// Upserts a product quantity in the user's Supabase `cart_items` table.
  Future<void> upsertCartItem({
    required String productId,
    required int quantity,
  }) {
    sessionCartQuantities[productId] = quantity;

    final Future<void> task = _performUpsertCartItem(
      productId: productId,
      quantity: quantity,
    );
    _pendingCartSync = task;
    return task.whenComplete(() {
      if (identical(_pendingCartSync, task)) {
        _pendingCartSync = null;
      }
    });
  }

  Future<void> _performUpsertCartItem({
    required String productId,
    required int quantity,
  }) async {
    final userId = SupabaseConfig.currentUser?.id;
    if (!SupabaseConfig.isInitialized || userId == null) return;

    try {
      await _ensureProfileExists();
      await SupabaseConfig.client.from(AppConstants.cartItemsTable).upsert(
        {
          AppConstants.colUserId: userId,
          AppConstants.colProductId: productId,
          AppConstants.colQuantity: quantity,
        },
        onConflict: '${AppConstants.colUserId},${AppConstants.colProductId}',
      );
    } catch (e) {
      debugPrint('HomeRepository.upsertCartItem error: $e');
    }
  }

  /// Adds [quantityToAdd] to the existing cart quantity for [productId],
  /// capped at [maxStock] if > 0. Returns the new total cart count across items.
  Future<int> addQuantityToCart({
    required String productId,
    required int quantityToAdd,
    int maxStock = 0,
  }) async {
    final currentMap = await fetchCartQuantities();
    final currentQty = currentMap[productId] ?? 0;
    var targetQty = currentQty + quantityToAdd;
    if (maxStock > 0 && targetQty > maxStock) {
      targetQty = maxStock;
    }

    await upsertCartItem(productId: productId, quantity: targetQty);
    currentMap[productId] = targetQty;
    return currentMap.values.fold<int>(0, (sum, qty) => sum + qty);
  }
}
