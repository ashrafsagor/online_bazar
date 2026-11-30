import '../../../../core/constants/app_constants.dart';

class ProductModel {
  final String id;
  final String shopId;
  final String shopName;
  final String categoryName;
  final String title;
  final String sku;
  final String description;
  final double price;
  final double? strikePrice;
  final int stock;
  final String unit;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final bool fastDispatch;
  final bool codAllowed;

  const ProductModel({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.categoryName,
    required this.title,
    required this.sku,
    required this.description,
    required this.price,
    this.strikePrice,
    required this.stock,
    required this.unit,
    required this.imageUrl,
    this.rating = 4.8,
    this.reviewCount = 24,
    this.fastDispatch = true,
    this.codAllowed = true,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: (map[AppConstants.colId] ?? '').toString(),
      shopId: (map[AppConstants.colShopId] ?? '').toString(),
      shopName: (map[AppConstants.colShopName] as String?)?.trim().isNotEmpty ==
              true
          ? map[AppConstants.colShopName] as String
          : AppConstants.appName,
      categoryName:
          (map[AppConstants.colCategoryName] as String?)?.trim().isNotEmpty ==
                  true
              ? map[AppConstants.colCategoryName] as String
              : AppConstants.catElectronicsKey,
      title: (map[AppConstants.colTitle] as String?) ?? '',
      sku: (map[AppConstants.colSku] as String?) ?? '',
      description: (map[AppConstants.colDescription] as String?) ?? '',
      price: _toDouble(map[AppConstants.colPrice]),
      strikePrice: map[AppConstants.colStrikePrice] != null
          ? _toDouble(map[AppConstants.colStrikePrice])
          : null,
      stock: _toInt(map[AppConstants.colStock], fallback: 10),
      unit: (map[AppConstants.colUnit] as String?) ?? '1 pc',
      imageUrl: (map[AppConstants.colImageUrl] as String?) ?? '',
      rating: _toDouble(map[AppConstants.colRating], fallback: 4.8),
      reviewCount: _toInt(map[AppConstants.colReviewCount], fallback: 24),
      fastDispatch: map[AppConstants.colFastDispatch] as bool? ?? true,
      codAllowed: map[AppConstants.colCodAllowed] as bool? ?? true,
    );
  }

  static double _toDouble(dynamic value, {double fallback = 0.0}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  bool get hasDiscount =>
      strikePrice != null && strikePrice! > price && strikePrice! > 0;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((strikePrice! - price) / strikePrice!) * 100).round();
  }

  bool get isLowStock => stock <= AppConstants.lowStockThreshold;

  String get formattedPrice => formatCurrency(price);

  String? get formattedStrikePrice =>
      hasDiscount ? formatCurrency(strikePrice!) : null;

  String? get formattedSavings =>
      hasDiscount ? formatCurrency(strikePrice! - price) : null;

  String get shopInitials {
    final parts = shopName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OB';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static String formatCurrency(double amount) {
    final intValue = amount.round().toString();
    final buffer = StringBuffer();
    final length = intValue.length;
    for (var i = 0; i < length; i++) {
      buffer.write(intValue[i]);
      final remaining = length - 1 - i;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }
    return '${AppConstants.currencySymbol}${buffer.toString()}';
  }

  /// Fallback products matching Stitch Customer Home Screen & Supabase seed data.
  static const List<ProductModel> fallbackProducts = [
    ProductModel(
      id: '22222222-2222-2222-2222-222222222201',
      shopId: '11111111-1111-1111-1111-111111111101',
      shopName: 'TechZone BD',
      categoryName: AppConstants.catElectronicsKey,
      title: 'Wireless ANC Earbuds Pro',
      sku: 'TZ-EB-101',
      description:
          'Active Noise Cancellation up to 42dB, 30-hour battery life with USB-C fast charging.',
      price: 1450,
      strikePrice: 1950,
      stock: 18,
      unit: '1 pair',
      imageUrl:
          'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=800&q=80',
      rating: 4.9,
      reviewCount: 128,
    ),
    ProductModel(
      id: '22222222-2222-2222-2222-222222222202',
      shopId: '11111111-1111-1111-1111-111111111102',
      shopName: 'Green Valley Mart',
      categoryName: AppConstants.catFreshProduceKey,
      title: 'Organic Himsagar Mango 2kg',
      sku: 'RF-MG-202',
      description:
          'Handpicked tree-ripened Himsagar mangoes directly from Rajshahi orchards.',
      price: 300,
      stock: 45,
      unit: '2 kg',
      imageUrl:
          'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=800&q=80',
      rating: 4.8,
      reviewCount: 94,
    ),
    ProductModel(
      id: '22222222-2222-2222-2222-222222222203',
      shopId: '11111111-1111-1111-1111-111111111103',
      shopName: 'Bengal Looms',
      categoryName: AppConstants.catFashionKey,
      title: 'Handloom Cotton Panjabi',
      sku: 'DT-PJ-303',
      description:
          'Breathable 100% combed Bangladeshi handloom cotton Panjabi with subtle embroidery.',
      price: 1200,
      strikePrice: 1500,
      stock: 12,
      unit: '1 pc',
      imageUrl:
          'https://images.unsplash.com/photo-1617137968427-85924c800a22?auto=format&fit=crop&w=800&q=80',
      rating: 4.7,
      reviewCount: 63,
    ),
    ProductModel(
      id: '22222222-2222-2222-2222-222222222204',
      shopId: '11111111-1111-1111-1111-111111111104',
      shopName: 'Green Valley Mart',
      categoryName: AppConstants.catGroceriesKey,
      title: 'Premium Chinigura Rice 5kg',
      sku: 'BD-RC-404',
      description:
          'Authentic first-grade Dinajpur Chinigura aromatic polao rice.',
      price: 680,
      stock: 30,
      unit: '5 kg',
      imageUrl:
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=800&q=80',
      rating: 4.9,
      reviewCount: 215,
    ),
  ];
}
