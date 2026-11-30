import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../account/presentation/cubit/account_state.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/seller_models.dart';

class SellerPortalState {
  final bool isLoading;
  final bool isSubmitting;
  final SellerShopModel shop;
  final List<SellerProductItem> products;
  final List<SellerOrderRecord> orders;
  final SellerDashboardMetrics metrics;
  final SellerInventoryFilter inventoryFilter;
  final SellerOrderFilter orderFilter;
  final String productSearchQuery;
  final String orderSearchQuery;
  final String selectedLanguage;
  final AppAppearanceMode appearanceMode;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const SellerPortalState({
    this.isLoading = true,
    this.isSubmitting = false,
    required this.shop,
    this.products = const [],
    this.orders = const [],
    required this.metrics,
    this.inventoryFilter = SellerInventoryFilter.all,
    this.orderFilter = SellerOrderFilter.all,
    this.productSearchQuery = '',
    this.orderSearchQuery = '',
    this.selectedLanguage = AppConstants.langCodeEn,
    this.appearanceMode = AppAppearanceMode.light,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  List<SellerProductItem> get filteredProducts {
    final query = productSearchQuery.trim().toLowerCase();
    return products.where((item) {
      final matchesFilter = switch (inventoryFilter) {
        SellerInventoryFilter.all => true,
        SellerInventoryFilter.active => item.isActive && !item.isOutOfStock,
        SellerInventoryFilter.lowStock => item.isLowStock || item.isOutOfStock,
        SellerInventoryFilter.paused => !item.isActive || item.isOutOfStock,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return item.product.title.toLowerCase().contains(query) ||
          item.product.sku.toLowerCase().contains(query) ||
          item.product.categoryName.toLowerCase().contains(query);
    }).toList();
  }

  List<SellerOrderRecord> get filteredOrders {
    final query = orderSearchQuery.trim().toLowerCase();
    return orders.where((record) {
      final status = record.order.status;
      final matchesFilter = switch (orderFilter) {
        SellerOrderFilter.all => true,
        SellerOrderFilter.pending => status == OrderStatus.pending,
        SellerOrderFilter.processing => status == OrderStatus.processing,
        SellerOrderFilter.shipped => status == OrderStatus.shipped,
        SellerOrderFilter.delivered => status == OrderStatus.delivered,
        SellerOrderFilter.cancelled => status == OrderStatus.cancelled,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return record.order.orderNumber.toLowerCase().contains(query) ||
          record.customerName.toLowerCase().contains(query) ||
          record.order.recipientPhone.toLowerCase().contains(query);
    }).toList();
  }

  int countProductsForFilter(SellerInventoryFilter filter) {
    return switch (filter) {
      SellerInventoryFilter.all => products.length,
      SellerInventoryFilter.active =>
        products.where((p) => p.isActive && !p.isOutOfStock).length,
      SellerInventoryFilter.lowStock =>
        products.where((p) => p.isLowStock || p.isOutOfStock).length,
      SellerInventoryFilter.paused =>
        products.where((p) => !p.isActive || p.isOutOfStock).length,
    };
  }

  int countOrdersForFilter(SellerOrderFilter filter) {
    return switch (filter) {
      SellerOrderFilter.all => orders.length,
      SellerOrderFilter.pending =>
        orders.where((o) => o.order.status == OrderStatus.pending).length,
      SellerOrderFilter.processing =>
        orders.where((o) => o.order.status == OrderStatus.processing).length,
      SellerOrderFilter.shipped =>
        orders.where((o) => o.order.status == OrderStatus.shipped).length,
      SellerOrderFilter.delivered =>
        orders.where((o) => o.order.status == OrderStatus.delivered).length,
      SellerOrderFilter.cancelled =>
        orders.where((o) => o.order.status == OrderStatus.cancelled).length,
    };
  }

  String get appearanceSubtitle => appearanceMode.label;

  String get statusLabel => shop.isOpen
      ? AppStrings.sellerOpenStatusBadge
      : AppStrings.sellerPausedStatusBadge;

  SellerPortalState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    SellerShopModel? shop,
    List<SellerProductItem>? products,
    List<SellerOrderRecord>? orders,
    SellerDashboardMetrics? metrics,
    SellerInventoryFilter? inventoryFilter,
    SellerOrderFilter? orderFilter,
    String? productSearchQuery,
    String? orderSearchQuery,
    String? selectedLanguage,
    AppAppearanceMode? appearanceMode,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isErrorFeedback,
  }) {
    return SellerPortalState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      shop: shop ?? this.shop,
      products: products ?? this.products,
      orders: orders ?? this.orders,
      metrics: metrics ?? this.metrics,
      inventoryFilter: inventoryFilter ?? this.inventoryFilter,
      orderFilter: orderFilter ?? this.orderFilter,
      productSearchQuery: productSearchQuery ?? this.productSearchQuery,
      orderSearchQuery: orderSearchQuery ?? this.orderSearchQuery,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: isErrorFeedback ?? false,
    );
  }
}
