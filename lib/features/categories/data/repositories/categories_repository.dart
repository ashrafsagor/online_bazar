import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/product_model.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../models/category_model.dart';

class CategoriesRepository {
  final HomeRepository _homeRepository;

  CategoriesRepository({HomeRepository? homeRepository})
    : _homeRepository = homeRepository ?? HomeRepository();

  Future<List<CategoryModel>> fetchCategories() async {
    if (!SupabaseConfig.isInitialized) {
      return CategoryModel.fallbackCategories;
    }

    try {
      final response = await SupabaseConfig.client
          .from(AppConstants.categoriesTable)
          .select()
          .eq(AppConstants.colIsActive, true)
          .order(AppConstants.colSortOrder, ascending: true);

      final rows = List<Map<String, dynamic>>.from(response as List);
      if (rows.isEmpty) {
        return CategoryModel.fallbackCategories;
      }

      return rows.map(CategoryModel.fromMap).toList();
    } catch (e) {
      debugPrint('CategoriesRepository.fetchCategories error: $e');
      return CategoryModel.fallbackCategories;
    }
  }

  Future<List<ProductModel>> fetchProducts() => _homeRepository.fetchProducts();

  Future<Set<String>> fetchFavoriteIds() => _homeRepository.fetchFavoriteIds();

  Future<Map<String, int>> fetchCartQuantities() =>
      _homeRepository.fetchCartQuantities();

  Future<void> toggleFavorite({
    required String productId,
    required bool isCurrentlyFavorite,
  }) => _homeRepository.toggleFavorite(
    productId: productId,
    isCurrentlyFavorite: isCurrentlyFavorite,
  );

  Future<void> upsertCartItem({
    required String productId,
    required int quantity,
  }) => _homeRepository.upsertCartItem(
    productId: productId,
    quantity: quantity,
  );
}
