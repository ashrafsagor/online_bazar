import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/product_model.dart';
import '../../../orders/data/models/order_model.dart';

enum SellerInventoryFilter { all, active, lowStock, paused }

enum SellerOrderFilter {
  all,
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
}

class SellerShopModel {
  final String id;
  final String ownerId;
  final String name;
  final String tagline;
  final String vendorCode;
  final String primaryCategory;
  final String phone;
  final String address;
  final String description;
  final String logoUrl;
  final String bannerUrl;
  final bool isOpen;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final String businessHours;
  final String payoutAccount;
  final bool instantOrderSound;
  final bool setupCompleted;

  const SellerShopModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.tagline,
    required this.vendorCode,
    required this.primaryCategory,
    required this.phone,
    required this.address,
    required this.description,
    this.logoUrl = '',
    this.bannerUrl = '',
    this.isOpen = true,
    this.isVerified = true,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.businessHours = 'Every Day • 9:00 AM – 10:00 PM',
    this.payoutAccount = 'bKash Personal • Not configured',
    this.instantOrderSound = true,
    this.setupCompleted = false,
  });

  factory SellerShopModel.fromMap(Map<String, dynamic> map) {
    final rawTagline = (map[AppConstants.colTagline] as String?)?.trim() ?? '';
    final rawCategory =
        (map[AppConstants.colPrimaryCategory] as String?)?.trim() ?? '';
    final rawPhone = (map[AppConstants.colPhone] as String?)?.trim() ?? '';

    return SellerShopModel(
      id: (map[AppConstants.colId] ?? 'shop-demo-1').toString(),
      ownerId: (map[AppConstants.colOwnerId] ?? '').toString(),
      name: (map[AppConstants.colName] as String?)?.trim().isNotEmpty == true
          ? map[AppConstants.colName] as String
          : AppConstants.defaultShopName,
      tagline: rawTagline.isNotEmpty
          ? rawTagline
          : AppConstants.defaultShopTagline,
      vendorCode:
          (map[AppConstants.colVendorCode] as String?) ?? '#VND-FV01',
      primaryCategory: rawCategory.isNotEmpty
          ? rawCategory
          : AppConstants.catGroceriesKey,
      phone: rawPhone.isNotEmpty ? rawPhone : AppConstants.defaultShopPhone,
      address:
          (map[AppConstants.colLocation] as String?)?.trim().isNotEmpty == true
              ? map[AppConstants.colLocation] as String
              : AppConstants.defaultShopLocation,
      description: (map[AppConstants.colDescription] as String?) ?? '',
      logoUrl: (map[AppConstants.colLogoUrl] as String?) ?? '',
      bannerUrl: (map[AppConstants.colBannerUrl] as String?) ?? '',
      isOpen: (map[AppConstants.colStatus] as String? ?? 'approved') ==
          'approved',
      isVerified: map[AppConstants.colIsVerified] as bool? ?? true,
      rating: 0.0,
      reviewCount: 0,
      setupCompleted:
          ((map[AppConstants.colDescription] as String?) ?? '').isNotEmpty ||
          ((map[AppConstants.colLogoUrl] as String?) ?? '').isNotEmpty ||
          ((map[AppConstants.colBannerUrl] as String?) ?? '').isNotEmpty,
    );
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  SellerShopModel copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? tagline,
    String? vendorCode,
    String? primaryCategory,
    String? phone,
    String? address,
    String? description,
    String? logoUrl,
    String? bannerUrl,
    bool? isOpen,
    bool? isVerified,
    double? rating,
    int? reviewCount,
    String? businessHours,
    String? payoutAccount,
    bool? instantOrderSound,
    bool? setupCompleted,
  }) {
    return SellerShopModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      vendorCode: vendorCode ?? this.vendorCode,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      isOpen: isOpen ?? this.isOpen,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      businessHours: businessHours ?? this.businessHours,
      payoutAccount: payoutAccount ?? this.payoutAccount,
      instantOrderSound: instantOrderSound ?? this.instantOrderSound,
      setupCompleted: setupCompleted ?? this.setupCompleted,
    );
  }

  factory SellerShopModel.defaultDemo({String ownerId = 'seller-demo-1'}) {
    return SellerShopModel(
      id: 'shop-fv-01',
      ownerId: ownerId,
      name: AppConstants.defaultShopName,
      tagline: AppConstants.defaultShopTagline,
      vendorCode: '#VND-FV01',
      primaryCategory: AppConstants.catGroceriesKey,
      phone: AppConstants.defaultShopPhone,
      address: AppConstants.defaultShopLocation,
      description:
          'Direct from local farms to Dhaka doorsteps with verified quality checks.',
      isOpen: true,
      isVerified: true,
      rating: 0.0,
      reviewCount: 0,
      setupCompleted: true,
    );
  }
}

class SellerProductItem {
  final ProductModel product;
  final bool isActive;

  const SellerProductItem({
    required this.product,
    this.isActive = true,
  });

  bool get isOutOfStock => product.stock <= 0;
  bool get isLowStock => product.stock > 0 && product.isLowStock;
  double get inventoryValue => product.price * product.stock;

  SellerProductItem copyWith({
    ProductModel? product,
    bool? isActive,
  }) {
    return SellerProductItem(
      product: product ?? this.product,
      isActive: isActive ?? this.isActive,
    );
  }
}

class SellerOrderRecord {
  final OrderModel order;
  final String customerName;

  const SellerOrderRecord({
    required this.order,
    required this.customerName,
  });

  double get platformFee => order.subtotal * AppConstants.defaultPlatformFeeRate;
  double get netPayout =>
      (order.subtotal - platformFee).clamp(0.0, double.infinity);

  String get formattedSubtotal => ProductModel.formatCurrency(order.subtotal);
  String get formattedPlatformFee => ProductModel.formatCurrency(platformFee);
  String get formattedNetPayout => ProductModel.formatCurrency(netPayout);

  SellerOrderRecord copyWith({
    OrderModel? order,
    String? customerName,
  }) {
    return SellerOrderRecord(
      order: order ?? this.order,
      customerName: customerName ?? this.customerName,
    );
  }
}

class SellerDashboardMetrics {
  final double balance;
  final double monthRevenue;
  final double todaySales;
  final double pendingPayout;
  final int pendingOrdersCount;
  final int activeProductsCount;
  final int lowStockCount;
  final int completedOrdersCount;
  final double totalInventoryValue;

  const SellerDashboardMetrics({
    required this.balance,
    required this.monthRevenue,
    required this.todaySales,
    required this.pendingPayout,
    required this.pendingOrdersCount,
    required this.activeProductsCount,
    required this.lowStockCount,
    required this.completedOrdersCount,
    required this.totalInventoryValue,
  });

  String get formattedBalance => ProductModel.formatCurrency(balance);
  String get formattedMonthRevenue => ProductModel.formatCurrency(monthRevenue);
  String get formattedTodaySales => ProductModel.formatCurrency(todaySales);
  String get formattedPendingPayout =>
      ProductModel.formatCurrency(pendingPayout);
  String get formattedInventoryValue =>
      ProductModel.formatCurrency(totalInventoryValue);
}
