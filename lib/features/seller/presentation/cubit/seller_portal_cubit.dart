import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../account/presentation/cubit/account_state.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../home/data/models/product_model.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/seller_models.dart';
import '../../data/repositories/seller_repository.dart';
import 'seller_portal_state.dart';

class SellerPortalCubit extends Cubit<SellerPortalState> {
  final SellerRepository _repository;
  final AuthRepository _authRepository;

  SellerPortalCubit({
    SellerRepository? repository,
    AuthRepository? authRepository,
  })  : _repository = repository ?? SellerRepository(),
        _authRepository = authRepository ?? const AuthRepository(),
        super(
          SellerPortalState(
            shop: SellerShopModel.defaultDemo(),
            metrics: const SellerDashboardMetrics(
              balance: 12450,
              monthRevenue: 48500,
              todaySales: 3280,
              pendingPayout: 4100,
              pendingOrdersCount: 1,
              activeProductsCount: 3,
              lowStockCount: 2,
              completedOrdersCount: 142,
              totalInventoryValue: 33700,
            ),
            selectedLanguage: AppStrings.currentLocale.languageCode,
            appearanceMode: _appearanceFromThemeMode(AppTheme.currentThemeMode),
          ),
        ) {
    loadPortalData();
  }

  Future<void> loadPortalData() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));

    final results = await Future.wait<dynamic>([
      _repository.fetchShopProfile(),
      _repository.fetchSellerProducts(),
      _repository.fetchSellerOrders(),
    ]);

    if (isClosed) return;

    final shop = results[0] as SellerShopModel;
    final products = results[1] as List<SellerProductItem>;
    final orders = results[2] as List<SellerOrderRecord>;

    final ratingStats = await _repository.fetchShopRatingStats(products);
    if (isClosed) return;

    final enrichedShop = shop.copyWith(
      rating: ratingStats.rating,
      reviewCount: ratingStats.reviewCount,
    );

    emit(
      state.copyWith(
        isLoading: false,
        shop: enrichedShop,
        products: products,
        orders: orders,
        metrics: _repository.computeMetrics(products, orders),
      ),
    );
  }

  Future<MediaUploadResult> uploadShopMedia({
    required Uint8List bytes,
    required String fileName,
    required bool isBanner,
  }) {
    return _repository.uploadShopMedia(
      bytes: bytes,
      fileName: fileName,
      isBanner: isBanner,
    );
  }

  Future<MediaUploadResult> uploadProductMedia({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _repository.uploadImageBytes(
      bytes: bytes,
      fileName: fileName,
      folder: 'products',
      filePrefix: 'product',
    );
  }

  Future<void> saveShopSetup({
    required String name,
    required String tagline,
    required String category,
    required String phone,
    required String address,
    required String description,
    String? logoUrl,
    String? bannerUrl,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    final updated = await _repository.saveShopProfile(
      state.shop.copyWith(
        name: name.trim().isNotEmpty ? name.trim() : state.shop.name,
        tagline: tagline.trim().isNotEmpty
            ? tagline.trim()
            : state.shop.tagline,
        primaryCategory: category,
        phone: phone.trim().isNotEmpty ? phone.trim() : state.shop.phone,
        address:
            address.trim().isNotEmpty ? address.trim() : state.shop.address,
        description: description.trim(),
        logoUrl: logoUrl ?? state.shop.logoUrl,
        bannerUrl: bannerUrl ?? state.shop.bannerUrl,
        setupCompleted: true,
      ),
    );
    if (isClosed) return;

    final products = await _repository.fetchSellerProducts();
    if (isClosed) return;

    emit(
      state.copyWith(
        isSubmitting: false,
        shop: updated,
        products: products,
        metrics: _repository.computeMetrics(products, state.orders),
        feedbackMessage: AppStrings.shopCreatedSuccess,
      ),
    );
  }

  Future<void> updateShopInfo(SellerShopModel updatedShop) async {
    final saved = await _repository.saveShopProfile(updatedShop);
    if (isClosed) return;
    emit(
      state.copyWith(
        shop: saved,
        feedbackMessage: AppStrings.profileUpdatedSuccess,
      ),
    );
  }

  Future<void> toggleStoreOpen(bool isOpen) async {
    final saved = await _repository.saveShopProfile(
      state.shop.copyWith(isOpen: isOpen),
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        shop: saved,
        feedbackMessage: isOpen
            ? AppStrings.acceptingOrdersSubtitle
            : AppStrings.vacationModeSubtitle,
      ),
    );
  }

  Future<void> toggleInstantOrderSound(bool enabled) async {
    final saved = await _repository.saveShopProfile(
      state.shop.copyWith(instantOrderSound: enabled),
    );
    if (isClosed) return;
    emit(state.copyWith(shop: saved));
  }

  void setInventoryFilter(SellerInventoryFilter filter) {
    emit(state.copyWith(inventoryFilter: filter, clearFeedback: true));
  }

  void setProductSearchQuery(String query) {
    emit(state.copyWith(productSearchQuery: query, clearFeedback: true));
  }

  void setOrderFilter(SellerOrderFilter filter) {
    emit(state.copyWith(orderFilter: filter, clearFeedback: true));
  }

  void setOrderSearchQuery(String query) {
    emit(state.copyWith(orderSearchQuery: query, clearFeedback: true));
  }

  Future<void> saveProduct(
    ProductModel product, {
    required bool isActive,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    final updated = await _repository.saveProduct(product, isActive: isActive);
    if (isClosed) return;

    emit(
      state.copyWith(
        isSubmitting: false,
        products: updated,
        metrics: _repository.computeMetrics(updated, state.orders),
        feedbackMessage: AppStrings.productSavedSuccess,
      ),
    );
  }

  Future<void> adjustStock(String productId, int delta) async {
    final updated = await _repository.adjustProductStock(productId, delta);
    if (isClosed) return;

    emit(
      state.copyWith(
        products: updated,
        metrics: _repository.computeMetrics(updated, state.orders),
        feedbackMessage: AppStrings.stockUpdatedMessage,
      ),
    );
  }

  Future<void> toggleProductActive(String productId, bool isActive) async {
    final updated = await _repository.toggleProductActive(productId, isActive);
    if (isClosed) return;

    emit(
      state.copyWith(
        products: updated,
        metrics: _repository.computeMetrics(updated, state.orders),
      ),
    );
  }

  Future<void> updateOrderStatus(
    String orderId,
    OrderStatus nextStatus, {
    String? customFeedback,
  }) async {
    final updatedOrders = await _repository.updateOrderStatus(
      orderId,
      nextStatus,
    );
    if (isClosed) return;

    emit(
      state.copyWith(
        orders: updatedOrders,
        metrics: _repository.computeMetrics(state.products, updatedOrders),
        feedbackMessage: customFeedback ??
            (nextStatus == OrderStatus.shipped
                ? AppStrings.markShippedSuccess
                : '${AppStrings.fulfillmentStatusTitle}: ${nextStatus.label}'),
      ),
    );
  }

  void withdrawBalance() {
    final amount = _repository.requestWithdrawAll(
      currentBalance: state.metrics.balance,
    );
    if (amount <= 0) return;

    emit(
      state.copyWith(
        metrics: _repository.computeMetrics(state.products, state.orders),
        feedbackMessage:
            '${AppStrings.withdrawSuccessMessage} (${ProductModel.formatCurrency(amount)})',
      ),
    );
  }

  void selectLanguage(String languageCode) {
    final normalizedCode = languageCode == AppConstants.langCodeBn
        ? AppConstants.langCodeBn
        : AppConstants.langCodeEn;
    AppStrings.setLanguageCode(normalizedCode);

    final languageDisplay = normalizedCode == AppConstants.langCodeBn
        ? AppStrings.languageBangla
        : AppStrings.languageEnglish;

    emit(
      state.copyWith(
        selectedLanguage: normalizedCode,
        feedbackMessage: '${AppStrings.languageTitle}: $languageDisplay',
      ),
    );
  }

  void selectAppearance(AppAppearanceMode mode) {
    AppTheme.setThemeMode(_themeModeFromAppearance(mode));
    emit(
      state.copyWith(
        appearanceMode: mode,
        feedbackMessage: mode.label,
      ),
    );
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    SellerRepository.resetSession();
  }

  static AppAppearanceMode _appearanceFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return AppAppearanceMode.light;
      case ThemeMode.dark:
        return AppAppearanceMode.dark;
      case ThemeMode.system:
        return AppAppearanceMode.system;
    }
  }

  static ThemeMode _themeModeFromAppearance(AppAppearanceMode mode) {
    switch (mode) {
      case AppAppearanceMode.light:
        return ThemeMode.light;
      case AppAppearanceMode.dark:
        return ThemeMode.dark;
      case AppAppearanceMode.system:
        return ThemeMode.system;
    }
  }
}
