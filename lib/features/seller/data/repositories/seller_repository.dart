import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/product_model.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/seller_models.dart';

class MediaUploadResult {
  final String? publicUrl;
  final String? errorMessage;

  const MediaUploadResult({this.publicUrl, this.errorMessage});

  bool get hasUrl => publicUrl != null && publicUrl!.isNotEmpty;
  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
}

class SellerRepository {
  static SellerShopModel? _sessionShop;
  static List<SellerProductItem>? _sessionProducts;
  static List<SellerOrderRecord>? _sessionOrders;
  static double _withdrawnTotal = 0;
  static Uint8List? sessionLogoBytes;
  static Uint8List? sessionBannerBytes;
  static final RegExp _uuidPattern = RegExp(r'^[0-9a-fA-F-]{36}$');

  static void resetSession() {
    _sessionShop = null;
    _sessionProducts = null;
    _sessionOrders = null;
    _withdrawnTotal = 0;
    sessionLogoBytes = null;
    sessionBannerBytes = null;
  }

  static bool get hasCompletedOnboarding =>
      _sessionShop?.setupCompleted ?? false;

  bool get _isLiveAuthenticated =>
      SupabaseConfig.isInitialized && SupabaseConfig.currentUser != null;

  Future<({double rating, int reviewCount})> fetchShopRatingStats(
    List<SellerProductItem> products,
  ) async {
    if (!_isLiveAuthenticated) {
      return (rating: 0.0, reviewCount: 0);
    }

    final productIds = products
        .map((p) => p.product.id)
        .where(_uuidPattern.hasMatch)
        .toList();
    if (productIds.isEmpty) {
      return (rating: 0.0, reviewCount: 0);
    }

    try {
      final response = await SupabaseConfig.client
          .from('product_reviews')
          .select('rating')
          .inFilter('product_id', productIds);

      final rows = List<Map<String, dynamic>>.from(response as List);
      if (rows.isEmpty) {
        return (rating: 0.0, reviewCount: 0);
      }

      var sum = 0.0;
      for (final r in rows) {
        final val = r['rating'];
        sum += val is num
            ? val.toDouble()
            : (double.tryParse(val?.toString() ?? '') ?? 5.0);
      }
      final avg = double.parse((sum / rows.length).toStringAsFixed(1));
      return (rating: avg, reviewCount: rows.length);
    } catch (_) {
      return (rating: 0.0, reviewCount: 0);
    }
  }

  Future<SellerShopModel> fetchShopProfile() async {
    if (_sessionShop != null) return _sessionShop!;

    final user = SupabaseConfig.currentUser;
    if (_isLiveAuthenticated && user != null) {
      try {
        final row = await SupabaseConfig.client
            .from(AppConstants.shopsTable)
            .select()
            .eq(AppConstants.colOwnerId, user.id)
            .maybeSingle();
        if (row != null) {
          final loaded = SellerShopModel.fromMap(row);
          _sessionShop = loaded;
          return loaded;
        }
      } catch (e) {
        debugPrint('SellerRepository.fetchShopProfile error: $e');
      }
    }

    _sessionShop = SellerShopModel.defaultDemo(
      ownerId: user?.id ?? 'seller-demo-1',
    );
    return _sessionShop!;
  }

  Future<MediaUploadResult> uploadImageBytes({
    required Uint8List bytes,
    required String fileName,
    required String folder,
    String filePrefix = 'image',
    bool cacheAsBanner = false,
    bool cacheAsLogo = false,
  }) async {
    if (cacheAsBanner) {
      sessionBannerBytes = bytes;
    }
    if (cacheAsLogo) {
      sessionLogoBytes = bytes;
    }

    final user = SupabaseConfig.currentUser;
    if (!_isLiveAuthenticated || user == null) {
      return const MediaUploadResult();
    }

    final ext = _extractImageExtension(fileName);
    final mimeType = ext == 'png'
        ? 'image/png'
        : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
    final storagePath =
        '$folder/${user.id}/${filePrefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    try {
      await SupabaseConfig.client.storage
          .from(AppConstants.productImagesBucket)
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(contentType: mimeType),
          );
      final publicUrl = SupabaseConfig.client.storage
          .from(AppConstants.productImagesBucket)
          .getPublicUrl(storagePath);
      return MediaUploadResult(publicUrl: publicUrl);
    } on StorageException catch (e) {
      debugPrint('SellerRepository.uploadImageBytes StorageException: ${e.message}');
      return MediaUploadResult(errorMessage: e.message);
    } catch (e) {
      debugPrint('SellerRepository.uploadImageBytes error: $e');
      return MediaUploadResult(errorMessage: e.toString());
    }
  }

  Future<MediaUploadResult> uploadShopMedia({
    required Uint8List bytes,
    required String fileName,
    required bool isBanner,
  }) {
    return uploadImageBytes(
      bytes: bytes,
      fileName: fileName,
      folder: 'shops',
      filePrefix: isBanner ? 'banner' : 'logo',
      cacheAsBanner: isBanner,
      cacheAsLogo: !isBanner,
    );
  }

  String _extractImageExtension(String fileName) {
    final lower = fileName.trim().toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    return 'jpg';
  }

  Future<SellerShopModel> saveShopProfile(SellerShopModel updated) async {
    final completed = updated.copyWith(setupCompleted: true);
    _sessionShop = completed;

    if (_sessionProducts != null) {
      _sessionProducts = _sessionProducts!
          .map(
            (item) => item.copyWith(
              product: ProductModel(
                id: item.product.id,
                shopId: completed.id,
                shopName: completed.name,
                categoryName: item.product.categoryName,
                title: item.product.title,
                sku: item.product.sku,
                description: item.product.description,
                price: item.product.price,
                strikePrice: item.product.strikePrice,
                stock: item.product.stock,
                unit: item.product.unit,
                imageUrl: item.product.imageUrl,
                rating: item.product.rating,
                reviewCount: item.product.reviewCount,
                fastDispatch: item.product.fastDispatch,
                codAllowed: item.product.codAllowed,
              ),
            ),
          )
          .toList();
    }

    final user = SupabaseConfig.currentUser;
    if (_isLiveAuthenticated && user != null) {
      final basePayload = <String, dynamic>{
        AppConstants.colName: completed.name,
        AppConstants.colLocation: completed.address,
        AppConstants.colDescription: completed.description.isNotEmpty
            ? completed.description
            : completed.tagline,
        AppConstants.colLogoUrl: completed.logoUrl,
        AppConstants.colStatus: completed.isOpen ? 'approved' : 'suspended',
      };

      final fullPayload = <String, dynamic>{
        ...basePayload,
        AppConstants.colTagline: completed.tagline,
        AppConstants.colPrimaryCategory: completed.primaryCategory,
        AppConstants.colPhone: completed.phone,
        AppConstants.colBannerUrl: completed.bannerUrl,
      };

      try {
        Map<String, dynamic>? row;
        try {
          row = await SupabaseConfig.client
              .from(AppConstants.shopsTable)
              .update(fullPayload)
              .eq(AppConstants.colOwnerId, user.id)
              .select()
              .maybeSingle();

          if (row == null) {
            final cleanId = user.id.replaceAll('-', '');
            final vendorCode =
                '#VND-${cleanId.substring(0, cleanId.length >= 4 ? 4 : cleanId.length).toUpperCase()}';
            row = await SupabaseConfig.client
                .from(AppConstants.shopsTable)
                .insert({
                  AppConstants.colOwnerId: user.id,
                  AppConstants.colVendorCode: vendorCode,
                  ...fullPayload,
                })
                .select()
                .maybeSingle();
          }
        } catch (schemaMismatchError) {
          debugPrint(
            'SellerRepository.saveShopProfile extended columns fallback: $schemaMismatchError',
          );
          row = await SupabaseConfig.client
              .from(AppConstants.shopsTable)
              .update(basePayload)
              .eq(AppConstants.colOwnerId, user.id)
              .select()
              .maybeSingle();
        }

        if (row != null) {
          _sessionShop = SellerShopModel.fromMap(row).copyWith(
            tagline: completed.tagline,
            primaryCategory: completed.primaryCategory,
            phone: completed.phone,
            logoUrl: completed.logoUrl.isNotEmpty
                ? completed.logoUrl
                : (row[AppConstants.colLogoUrl] as String? ?? ''),
            bannerUrl: completed.bannerUrl.isNotEmpty
                ? completed.bannerUrl
                : (row[AppConstants.colBannerUrl] as String? ?? ''),
            businessHours: completed.businessHours,
            payoutAccount: completed.payoutAccount,
            instantOrderSound: completed.instantOrderSound,
            setupCompleted: true,
          );
          return _sessionShop!;
        }
      } catch (e) {
        debugPrint('SellerRepository.saveShopProfile error: $e');
      }
    }

    return completed;
  }

  Future<List<SellerProductItem>> fetchSellerProducts() async {
    final user = SupabaseConfig.currentUser;
    if (_isLiveAuthenticated && user != null) {
      try {
        final shop = await fetchShopProfile();
        final filter = _uuidPattern.hasMatch(shop.id)
            ? '${AppConstants.colSellerId}.eq.${user.id},${AppConstants.colShopId}.eq.${shop.id}'
            : '${AppConstants.colSellerId}.eq.${user.id}';

        final response = await SupabaseConfig.client
            .from(AppConstants.productsTable)
            .select()
            .or(filter)
            .order(AppConstants.colCreatedAt, ascending: false);

        final rows = List<Map<String, dynamic>>.from(response as List);
        _sessionProducts = rows.map((row) {
          final product = ProductModel.fromMap(row);
          final active = row[AppConstants.colIsActive] as bool? ?? true;
          return SellerProductItem(product: product, isActive: active);
        }).toList();
        return List<SellerProductItem>.from(_sessionProducts!);
      } catch (e) {
        debugPrint('SellerRepository.fetchSellerProducts error: $e');
        if (_sessionProducts != null) {
          return List<SellerProductItem>.from(_sessionProducts!);
        }
        return const [];
      }
    }

    if (_sessionProducts != null) {
      return List<SellerProductItem>.from(_sessionProducts!);
    }
    _sessionProducts = _seedSellerProducts();
    return List<SellerProductItem>.from(_sessionProducts!);
  }

  Future<List<SellerProductItem>> saveProduct(
    ProductModel product, {
    required bool isActive,
  }) async {
    final current = await fetchSellerProducts();
    final shop = await fetchShopProfile();
    final user = SupabaseConfig.currentUser;

    final generatedSku = product.sku.isNotEmpty
        ? product.sku
        : 'OB-${product.categoryName.substring(0, 3).toUpperCase()}-${100 + current.length}';

    var normalizedId = product.id.isNotEmpty
        ? product.id
        : 'seller-prod-${DateTime.now().millisecondsSinceEpoch}';
    final effectiveActive = isActive && product.stock > 0;

    if (_isLiveAuthenticated && user != null) {
      try {
        final payload = <String, dynamic>{
          if (_uuidPattern.hasMatch(shop.id)) AppConstants.colShopId: shop.id,
          AppConstants.colSellerId: user.id,
          AppConstants.colShopName: shop.name,
          AppConstants.colCategoryName: product.categoryName,
          AppConstants.colTitle: product.title,
          AppConstants.colSku: generatedSku,
          AppConstants.colDescription: product.description,
          AppConstants.colPrice: product.price,
          AppConstants.colStrikePrice: product.strikePrice,
          AppConstants.colStock: product.stock,
          AppConstants.colUnit: product.unit,
          AppConstants.colImageUrl: product.imageUrl,
          AppConstants.colFastDispatch: product.fastDispatch,
          AppConstants.colCodAllowed: product.codAllowed,
          AppConstants.colIsActive: effectiveActive,
        };

        final Map<String, dynamic> savedRow;
        if (_uuidPattern.hasMatch(product.id)) {
          savedRow = await SupabaseConfig.client
              .from(AppConstants.productsTable)
              .update(payload)
              .eq(AppConstants.colId, product.id)
              .select()
              .single();
        } else {
          savedRow = await SupabaseConfig.client
              .from(AppConstants.productsTable)
              .insert(payload)
              .select()
              .single();
        }

        normalizedId = (savedRow[AppConstants.colId] ?? normalizedId).toString();
      } catch (e) {
        debugPrint('SellerRepository.saveProduct error: $e');
      }
    }

    final normalizedProduct = ProductModel(
      id: normalizedId,
      shopId: shop.id,
      shopName: shop.name,
      categoryName: product.categoryName,
      title: product.title,
      sku: generatedSku,
      description: product.description,
      price: product.price,
      strikePrice: product.strikePrice,
      stock: product.stock,
      unit: product.unit,
      imageUrl: product.imageUrl,
      rating: product.rating,
      reviewCount: product.reviewCount,
      fastDispatch: product.fastDispatch,
      codAllowed: product.codAllowed,
    );

    final updatedItem = SellerProductItem(
      product: normalizedProduct,
      isActive: effectiveActive,
    );

    final existingIndex = current.indexWhere((e) => e.product.id == normalizedId);
    if (existingIndex >= 0) {
      current[existingIndex] = updatedItem;
    } else {
      current.insert(0, updatedItem);
    }
    _sessionProducts = current;
    return List<SellerProductItem>.from(current);
  }

  Future<List<SellerProductItem>> adjustProductStock(
    String productId,
    int delta,
  ) async {
    final current = await fetchSellerProducts();
    final idx = current.indexWhere((item) => item.product.id == productId);
    if (idx < 0) return current;

    final existing = current[idx];
    final nextStock = (existing.product.stock + delta).clamp(0, 99999);
    final nextActive = nextStock > 0 ? existing.isActive : false;

    final updatedProduct = ProductModel(
      id: existing.product.id,
      shopId: existing.product.shopId,
      shopName: existing.product.shopName,
      categoryName: existing.product.categoryName,
      title: existing.product.title,
      sku: existing.product.sku,
      description: existing.product.description,
      price: existing.product.price,
      strikePrice: existing.product.strikePrice,
      stock: nextStock,
      unit: existing.product.unit,
      imageUrl: existing.product.imageUrl,
      rating: existing.product.rating,
      reviewCount: existing.product.reviewCount,
      fastDispatch: existing.product.fastDispatch,
      codAllowed: existing.product.codAllowed,
    );

    current[idx] = existing.copyWith(
      product: updatedProduct,
      isActive: nextActive,
    );
    _sessionProducts = current;

    if (_isLiveAuthenticated && _uuidPattern.hasMatch(productId)) {
      try {
        await SupabaseConfig.client
            .from(AppConstants.productsTable)
            .update({
              AppConstants.colStock: nextStock,
              AppConstants.colIsActive: nextActive,
              AppConstants.colUpdatedAt: DateTime.now().toIso8601String(),
            })
            .eq(AppConstants.colId, productId);
      } catch (e) {
        debugPrint('SellerRepository.adjustProductStock error: $e');
      }
    }

    return List<SellerProductItem>.from(current);
  }

  Future<List<SellerProductItem>> toggleProductActive(
    String productId,
    bool isActive,
  ) async {
    final current = await fetchSellerProducts();
    final idx = current.indexWhere((item) => item.product.id == productId);
    if (idx < 0) return current;

    current[idx] = current[idx].copyWith(isActive: isActive);
    _sessionProducts = current;

    if (_isLiveAuthenticated && _uuidPattern.hasMatch(productId)) {
      try {
        await SupabaseConfig.client
            .from(AppConstants.productsTable)
            .update({
              AppConstants.colIsActive: isActive,
              AppConstants.colUpdatedAt: DateTime.now().toIso8601String(),
            })
            .eq(AppConstants.colId, productId);
      } catch (e) {
        debugPrint('SellerRepository.toggleProductActive error: $e');
      }
    }

    return List<SellerProductItem>.from(current);
  }

  Future<List<SellerOrderRecord>> fetchSellerOrders() async {
    final user = SupabaseConfig.currentUser;
    if (_isLiveAuthenticated && user != null) {
      try {
        final results = await Future.wait<dynamic>([
          fetchShopProfile(),
          fetchSellerProducts(),
        ]);
        final shop = results[0] as SellerShopModel;
        final products = results[1] as List<SellerProductItem>;
        final sellerProductIds =
            products.map((p) => p.product.id).where(_uuidPattern.hasMatch).toSet();

        final itemQueries = <Future<dynamic>>[
          SupabaseConfig.client
              .from(AppConstants.orderItemsTable)
              .select()
              .eq(AppConstants.colSellerId, user.id),
          if (_uuidPattern.hasMatch(shop.id))
            SupabaseConfig.client
                .from(AppConstants.orderItemsTable)
                .select()
                .eq(AppConstants.colShopId, shop.id),
          if (sellerProductIds.isNotEmpty)
            SupabaseConfig.client
                .from(AppConstants.orderItemsTable)
                .select()
                .inFilter(AppConstants.colProductId, sellerProductIds.toList()),
        ];

        final queryResponses = await Future.wait<dynamic>(itemQueries);
        final List<Map<String, dynamic>> rawItems = [];
        for (final res in queryResponses) {
          rawItems.addAll(List<Map<String, dynamic>>.from(res as List));
        }

        final Map<String, List<OrderItemModel>> itemsByOrderId = {};
        for (final row in rawItems) {
          final item = OrderItemModel.fromMap(row);
          final list = itemsByOrderId.putIfAbsent(item.orderId, () => []);
          if (!list.any((existing) => existing.id == item.id)) {
            list.add(item);
          }
        }

        final orderIds = itemsByOrderId.keys.where(_uuidPattern.hasMatch).toList();
        final List<Map<String, dynamic>> orderRows = [];

        if (orderIds.isNotEmpty) {
          final rows = await SupabaseConfig.client
              .from(AppConstants.ordersTable)
              .select()
              .inFilter(AppConstants.colId, orderIds)
              .order(AppConstants.colCreatedAt, ascending: false);
          orderRows.addAll(List<Map<String, dynamic>>.from(rows as List));
        } else if (_uuidPattern.hasMatch(shop.id)) {
          final rows = await SupabaseConfig.client
              .from(AppConstants.ordersTable)
              .select()
              .eq(AppConstants.colShopId, shop.id)
              .order(AppConstants.colCreatedAt, ascending: false);
          orderRows.addAll(List<Map<String, dynamic>>.from(rows as List));
        }

        final buyerIds = orderRows
            .map((r) => (r[AppConstants.colBuyerId] ?? '').toString())
            .where(_uuidPattern.hasMatch)
            .toSet()
            .toList();

        final Map<String, String> buyerNamesById = {};
        if (buyerIds.isNotEmpty) {
          final profiles = await SupabaseConfig.client
              .from(AppConstants.profilesTable)
              .select('${AppConstants.colId}, ${AppConstants.colFullName}')
              .inFilter(AppConstants.colId, buyerIds);
          for (final p in List<Map<String, dynamic>>.from(profiles as List)) {
            final id = (p[AppConstants.colId] ?? '').toString();
            final name = (p[AppConstants.colFullName] as String?)?.trim() ?? '';
            if (id.isNotEmpty && name.isNotEmpty) {
              buyerNamesById[id] = name;
            }
          }
        }

        _sessionOrders = orderRows.map((row) {
          final id = (row[AppConstants.colId] ?? '').toString();
          final buyerId = (row[AppConstants.colBuyerId] ?? '').toString();
          final order = OrderModel.fromMap(
            row,
            items: itemsByOrderId[id] ?? const [],
          );
          final orderRecipientName =
              (row[AppConstants.colRecipientName] as String?)?.trim() ?? '';
          final customerName = orderRecipientName.isNotEmpty
              ? orderRecipientName
              : (buyerNamesById[buyerId] ?? order.recipientPhone);
          return SellerOrderRecord(
            order: order,
            customerName:
                customerName.isNotEmpty ? customerName : 'Customer',
          );
        }).toList();

        return List<SellerOrderRecord>.from(_sessionOrders!);
      } catch (e) {
        debugPrint('SellerRepository.fetchSellerOrders error: $e');
        return List<SellerOrderRecord>.from(_sessionOrders ?? const []);
      }
    }

    if (_sessionOrders != null) {
      return List<SellerOrderRecord>.from(_sessionOrders!);
    }
    _sessionOrders = _seedSellerOrders();
    return List<SellerOrderRecord>.from(_sessionOrders!);
  }

  Future<List<SellerOrderRecord>> updateOrderStatus(
    String orderId,
    OrderStatus nextStatus,
  ) async {
    final current = await fetchSellerOrders();
    final idx = current.indexWhere((record) => record.order.id == orderId);
    if (idx < 0) return current;

    final existing = current[idx];
    final nextPaymentStatus = nextStatus == OrderStatus.delivered
        ? 'paid'
        : existing.order.paymentStatus;

    current[idx] = existing.copyWith(
      order: existing.order.copyWith(
        status: nextStatus,
        paymentStatus: nextPaymentStatus,
      ),
    );
    _sessionOrders = current;

    if (_isLiveAuthenticated && _uuidPattern.hasMatch(orderId)) {
      try {
        await SupabaseConfig.client
            .from(AppConstants.ordersTable)
            .update({
              AppConstants.colStatus: nextStatus.dbValue,
              AppConstants.colPaymentStatus: nextPaymentStatus,
              AppConstants.colUpdatedAt: DateTime.now().toIso8601String(),
            })
            .eq(AppConstants.colId, orderId);
      } catch (e) {
        debugPrint('SellerRepository.updateOrderStatus error: $e');
      }
    }

    return List<SellerOrderRecord>.from(current);
  }

  SellerDashboardMetrics computeMetrics(
    List<SellerProductItem> products,
    List<SellerOrderRecord> orders,
  ) {
    final pendingCount =
        orders.where((o) => o.order.status == OrderStatus.pending).length;
    final deliveredOrders =
        orders.where((o) => o.order.status == OrderStatus.delivered).toList();
    final activeCount = products.where((p) => p.isActive).length;
    final lowStockCount =
        products.where((p) => p.isLowStock || p.isOutOfStock).length;
    final inventoryValue = products.fold<double>(
      0,
      (sum, item) => sum + item.inventoryValue,
    );

    final pendingAmount = orders
        .where(
          (o) =>
              o.order.status == OrderStatus.pending ||
              o.order.status == OrderStatus.processing ||
              o.order.status == OrderStatus.shipped,
        )
        .fold<double>(0, (sum, o) => sum + o.netPayout);

    if (_isLiveAuthenticated) {
      final now = DateTime.now();
      final deliveredNet = deliveredOrders.fold<double>(
        0,
        (sum, o) => sum + o.netPayout,
      );
      final monthTotal = orders
          .where(
            (o) =>
                o.order.status != OrderStatus.cancelled &&
                o.order.createdAt.year == now.year &&
                o.order.createdAt.month == now.month,
          )
          .fold<double>(0, (sum, o) => sum + o.netPayout);
      final todayTotal = orders
          .where(
            (o) =>
                o.order.status != OrderStatus.cancelled &&
                o.order.createdAt.year == now.year &&
                o.order.createdAt.month == now.month &&
                o.order.createdAt.day == now.day,
          )
          .fold<double>(0, (sum, o) => sum + o.netPayout);

      return SellerDashboardMetrics(
        balance: (deliveredNet - _withdrawnTotal).clamp(0.0, double.infinity),
        monthRevenue: monthTotal,
        todaySales: todayTotal,
        pendingPayout: pendingAmount,
        pendingOrdersCount: pendingCount,
        activeProductsCount: activeCount,
        lowStockCount: lowStockCount,
        completedOrdersCount: deliveredOrders.length,
        totalInventoryValue: inventoryValue,
      );
    }

    final balance = (12450.0 - _withdrawnTotal).clamp(0.0, double.infinity);

    return SellerDashboardMetrics(
      balance: balance,
      monthRevenue: 48500.0,
      todaySales: 3280.0,
      pendingPayout: pendingAmount,
      pendingOrdersCount: pendingCount,
      activeProductsCount: activeCount,
      lowStockCount: lowStockCount,
      completedOrdersCount: deliveredOrders.length + 141,
      totalInventoryValue: inventoryValue,
    );
  }

  double requestWithdrawAll({double currentBalance = 12450.0}) {
    if (currentBalance <= 0) return 0;
    _withdrawnTotal += currentBalance;
    return currentBalance;
  }

  static List<SellerProductItem> _seedSellerProducts() {
    return [
      SellerProductItem(
        product: const ProductModel(
          id: 'sp-1',
          shopId: 'shop-fv-01',
          shopName: AppConstants.defaultShopName,
          categoryName: AppConstants.catFreshProduceKey,
          title: 'Fresh Bogura Potatoes',
          sku: 'OB-PRD-012',
          description:
              'Newly harvested red-skin Bogura potatoes, hand-sorted daily for freshness.',
          price: 45,
          strikePrice: 55,
          stock: 84,
          unit: '1 kg',
          imageUrl:
              'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=600&q=80',
          rating: 4.9,
          reviewCount: 48,
        ),
        isActive: true,
      ),
      SellerProductItem(
        product: const ProductModel(
          id: 'sp-2',
          shopId: 'shop-fv-01',
          shopName: AppConstants.defaultShopName,
          categoryName: AppConstants.catGroceriesKey,
          title: 'Premium Miniket Rice (5 kg)',
          sku: 'OB-GRO-004',
          description:
              'Polished aromatic aged Miniket rice sourced directly from Dinajpur mills.',
          price: 420,
          strikePrice: 460,
          stock: 12,
          unit: '5 kg pack',
          imageUrl:
              'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=600&q=80',
          rating: 4.8,
          reviewCount: 73,
        ),
        isActive: true,
      ),
      SellerProductItem(
        product: const ProductModel(
          id: 'sp-3',
          shopId: 'shop-fv-01',
          shopName: AppConstants.defaultShopName,
          categoryName: AppConstants.catElectronicsKey,
          title: 'Wireless Audio Earbuds Pro',
          sku: 'OB-ELC-089',
          description:
              'Bluetooth 5.3 ENC earbuds with 30-hour USB-C charging case.',
          price: 2150,
          strikePrice: 2490,
          stock: 0,
          unit: '1 pc',
          imageUrl:
              'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=600&q=80',
          rating: 4.7,
          reviewCount: 29,
        ),
        isActive: false,
      ),
      SellerProductItem(
        product: const ProductModel(
          id: 'sp-4',
          shopId: 'shop-fv-01',
          shopName: AppConstants.defaultShopName,
          categoryName: AppConstants.catGroceriesKey,
          title: 'Organic Sundarban Honey (500g)',
          sku: 'OB-GRO-108',
          description:
              '100% pure natural raw honey collected directly from Sundarbans mangrove forest.',
          price: 450,
          strikePrice: 520,
          stock: 50,
          unit: '500g jar',
          imageUrl:
              'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=600&q=80',
          rating: 4.9,
          reviewCount: 64,
        ),
        isActive: true,
      ),
    ];
  }

  static List<SellerOrderRecord> _seedSellerOrders() {
    final now = DateTime.now();
    return [
      SellerOrderRecord(
        customerName: 'Rahim Ahmed',
        order: OrderModel(
          id: 'so-2481',
          orderNumber: '#OB-2481',
          buyerId: 'buyer-rahim',
          subtotal: 1450,
          deliveryFee: 60,
          discount: 0,
          totalAmount: 1450,
          paymentMethod: AppConstants.paymentMethodCod,
          paymentStatus: 'pending',
          status: OrderStatus.pending,
          deliveryAddress: 'House 14/B, Road 5, Dhanmondi, Dhaka 1209',
          recipientPhone: '01711-223344',
          notes: 'Please deliver after 4:00 PM.',
          createdAt: now.subtract(const Duration(minutes: 2)),
          items: const [
            OrderItemModel(
              id: 'soi-1',
              orderId: 'so-2481',
              productId: 'sp-4',
              shopId: 'shop-fv-01',
              productTitle: 'Organic Sundarban Honey (500g)',
              productImage:
                  'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=600&q=80',
              unitPrice: 450,
              quantity: 2,
              lineTotal: 900,
            ),
            OrderItemModel(
              id: 'soi-2',
              orderId: 'so-2481',
              productId: 'sp-1',
              shopId: 'shop-fv-01',
              productTitle: 'Fresh Bogura Potatoes (1kg)',
              productImage:
                  'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=600&q=80',
              unitPrice: 550,
              quantity: 1,
              lineTotal: 550,
            ),
          ],
        ),
      ),
      SellerOrderRecord(
        customerName: 'Nusrat Jahan',
        order: OrderModel(
          id: 'so-2479',
          orderNumber: '#OB-2479',
          buyerId: 'buyer-nusrat',
          subtotal: 1260,
          deliveryFee: 60,
          discount: 0,
          totalAmount: 1260,
          paymentMethod: AppConstants.paymentMethodSslCommerz,
          paymentStatus: 'paid',
          status: OrderStatus.processing,
          deliveryAddress: 'Uttara Sector 11, Avenue 4, Dhaka',
          recipientPhone: '01822-998877',
          notes: '',
          createdAt: now.subtract(const Duration(minutes: 38)),
          items: const [
            OrderItemModel(
              id: 'soi-3',
              orderId: 'so-2479',
              productId: 'sp-2',
              shopId: 'shop-fv-01',
              productTitle: 'Premium Miniket Rice (5 kg)',
              productImage:
                  'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=600&q=80',
              unitPrice: 420,
              quantity: 3,
              lineTotal: 1260,
            ),
          ],
        ),
      ),
      SellerOrderRecord(
        customerName: 'Tanvir Hasan',
        order: OrderModel(
          id: 'so-2475',
          orderNumber: '#OB-2475',
          buyerId: 'buyer-tanvir',
          subtotal: 2150,
          deliveryFee: 40,
          discount: 0,
          totalAmount: 2190,
          paymentMethod: AppConstants.paymentMethodSslCommerz,
          paymentStatus: 'paid',
          status: OrderStatus.shipped,
          deliveryAddress: 'House 22, Road 11, Banani, Dhaka 1213',
          recipientPhone: '01911-554433',
          notes: 'Call before arrival.',
          createdAt: now.subtract(const Duration(days: 1)),
          items: const [
            OrderItemModel(
              id: 'soi-4',
              orderId: 'so-2475',
              productId: 'sp-3',
              shopId: 'shop-fv-01',
              productTitle: 'Wireless Audio Earbuds Pro',
              productImage:
                  'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=600&q=80',
              unitPrice: 2150,
              quantity: 1,
              lineTotal: 2150,
            ),
          ],
        ),
      ),
      SellerOrderRecord(
        customerName: 'Sumaiya Akhter',
        order: OrderModel(
          id: 'so-2470',
          orderNumber: '#OB-2470',
          buyerId: 'buyer-sumaiya',
          subtotal: 3800,
          deliveryFee: 0,
          discount: 0,
          totalAmount: 3800,
          paymentMethod: AppConstants.paymentMethodCod,
          paymentStatus: 'paid',
          status: OrderStatus.delivered,
          deliveryAddress: 'Section 10, Block C, Mirpur, Dhaka 1216',
          recipientPhone: '01688-112233',
          notes: '',
          createdAt: now.subtract(const Duration(days: 3)),
          items: const [
            OrderItemModel(
              id: 'soi-5',
              orderId: 'so-2470',
              productId: 'sp-2',
              shopId: 'shop-fv-01',
              productTitle: 'Premium Miniket Rice (5 kg)',
              productImage:
                  'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=600&q=80',
              unitPrice: 420,
              quantity: 5,
              lineTotal: 2100,
            ),
            OrderItemModel(
              id: 'soi-6',
              orderId: 'so-2470',
              productId: 'sp-4',
              shopId: 'shop-fv-01',
              productTitle: 'Organic Sundarban Honey (500g)',
              productImage:
                  'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=600&q=80',
              unitPrice: 450,
              quantity: 4,
              lineTotal: 1700,
            ),
          ],
        ),
      ),
    ];
  }
}
