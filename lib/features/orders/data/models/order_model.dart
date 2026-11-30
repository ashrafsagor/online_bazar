import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../home/data/models/product_model.dart';

enum OrderStatus {
  pending('pending', 1),
  processing('processing', 2),
  shipped('shipped', 4),
  delivered('delivered', 5),
  cancelled('cancelled', 0);

  final String dbValue;
  final int trackingStep;

  const OrderStatus(this.dbValue, this.trackingStep);

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return AppStrings.orderStatusPending;
      case OrderStatus.processing:
        return AppStrings.orderStatusProcessing;
      case OrderStatus.shipped:
        return AppStrings.orderStatusShipped;
      case OrderStatus.delivered:
        return AppStrings.orderStatusDelivered;
      case OrderStatus.cancelled:
        return AppStrings.orderStatusCancelled;
    }
  }

  static OrderStatus fromDb(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final status in OrderStatus.values) {
      if (status.dbValue == normalized) return status;
    }
    return OrderStatus.processing;
  }

  bool get isActive =>
      this == OrderStatus.pending ||
      this == OrderStatus.processing ||
      this == OrderStatus.shipped;

  Color get textColor {
    switch (this) {
      case OrderStatus.pending:
        return AppColors.amber700;
      case OrderStatus.processing:
        return AppColors.vendorSky700;
      case OrderStatus.shipped:
        return AppColors.primaryDark;
      case OrderStatus.delivered:
        return AppColors.emerald800;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  Color get bgColor {
    switch (this) {
      case OrderStatus.pending:
        return AppColors.nagadBg;
      case OrderStatus.processing:
        return AppColors.vendorSky100;
      case OrderStatus.shipped:
        return AppColors.primarySoftBg;
      case OrderStatus.delivered:
        return AppColors.primarySoftBorder;
      case OrderStatus.cancelled:
        return AppColors.rose50;
    }
  }

  Color adaptiveTextColor(AppThemeColors colors) {
    switch (this) {
      case OrderStatus.pending:
        return colors.amberText;
      case OrderStatus.processing:
        return colors.skyText;
      case OrderStatus.shipped:
        return colors.primaryText;
      case OrderStatus.delivered:
        return colors.primaryText;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  Color adaptiveBgColor(AppThemeColors colors) {
    switch (this) {
      case OrderStatus.pending:
        return colors.amberPillBg;
      case OrderStatus.processing:
        return colors.skyPillBg;
      case OrderStatus.shipped:
        return colors.primarySoftBg;
      case OrderStatus.delivered:
        return colors.primarySoftBorder;
      case OrderStatus.cancelled:
        return colors.roseSoftBg;
    }
  }
}

class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final String shopId;
  final String productTitle;
  final String productImage;
  final double unitPrice;
  final int quantity;
  final double lineTotal;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.shopId,
    required this.productTitle,
    required this.productImage,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: (map[AppConstants.colId] ?? '').toString(),
      orderId: (map[AppConstants.colOrderId] ?? '').toString(),
      productId: (map[AppConstants.colProductId] ?? '').toString(),
      shopId: (map[AppConstants.colShopId] ?? '').toString(),
      productTitle: (map[AppConstants.colProductTitle] as String?) ?? '',
      productImage: (map[AppConstants.colProductImage] as String?) ?? '',
      unitPrice: _toDouble(map[AppConstants.colUnitPrice]),
      quantity: _toInt(map[AppConstants.colQuantity], fallback: 1),
      lineTotal: _toDouble(map[AppConstants.colLineTotal]),
    );
  }

  String get formattedUnitPrice => ProductModel.formatCurrency(unitPrice);
  String get formattedLineTotal => ProductModel.formatCurrency(lineTotal);

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value, {int fallback = 1}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String buyerId;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final OrderStatus status;
  final String deliveryAddress;
  final String recipientPhone;
  final String notes;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.buyerId,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.deliveryAddress,
    required this.recipientPhone,
    required this.notes,
    required this.createdAt,
    this.items = const [],
  });

  factory OrderModel.fromMap(
    Map<String, dynamic> map, {
    List<OrderItemModel> items = const [],
  }) {
    final rawCreated = (map[AppConstants.colCreatedAt] ?? '').toString();
    return OrderModel(
      id: (map[AppConstants.colId] ?? '').toString(),
      orderNumber: (map[AppConstants.colOrderNumber] as String?) ?? '#ORD-0000',
      buyerId: (map[AppConstants.colBuyerId] ?? '').toString(),
      subtotal: OrderItemModel._toDouble(map[AppConstants.colSubtotal]),
      deliveryFee: OrderItemModel._toDouble(map[AppConstants.colDeliveryFee]),
      discount: OrderItemModel._toDouble(map[AppConstants.colDiscount]),
      totalAmount: OrderItemModel._toDouble(map[AppConstants.colTotalAmount]),
      paymentMethod:
          (map[AppConstants.colPaymentMethod] as String?) ??
          AppConstants.paymentMethodCod,
      paymentStatus: (map[AppConstants.colPaymentStatus] as String?) ?? 'pending',
      status: OrderStatus.fromDb(map[AppConstants.colStatus] as String?),
      deliveryAddress:
          (map[AppConstants.colDeliveryAddress] as String?) ??
          AppConstants.defaultDeliveryAddress,
      recipientPhone:
          (map[AppConstants.colRecipientPhone] as String?) ??
          AppConstants.defaultCustomerPhone,
      notes: (map[AppConstants.colNotes] as String?) ?? '',
      createdAt: DateTime.tryParse(rawCreated)?.toLocal() ?? DateTime.now(),
      items: items,
    );
  }

  OrderModel copyWith({
    OrderStatus? status,
    String? paymentStatus,
    List<OrderItemModel>? items,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      buyerId: buyerId,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress,
      recipientPhone: recipientPhone,
      notes: notes,
      createdAt: createdAt,
      items: items ?? this.items,
    );
  }

  int get totalItemCount =>
      items.isEmpty ? 1 : items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get uniqueShopCount {
    final shops = items.map((e) => e.shopId).where((id) => id.isNotEmpty).toSet();
    return shops.isEmpty ? 1 : shops.length;
  }

  String get formattedSubtotal => ProductModel.formatCurrency(subtotal);
  String get formattedDeliveryFee => ProductModel.formatCurrency(deliveryFee);
  String get formattedDiscount => ProductModel.formatCurrency(discount);
  String get formattedTotal => ProductModel.formatCurrency(totalAmount);

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[(createdAt.month - 1).clamp(0, 11)];
    return '${createdAt.day} $month ${createdAt.year}';
  }

  String get paymentBadgeText {
    if (paymentStatus.toLowerCase() == 'paid') {
      return '$paymentMethod Verified';
    }
    if (paymentMethod == AppConstants.paymentMethodCod) {
      return 'Cash on Delivery';
    }
    return '$paymentMethod • $paymentStatus';
  }

  static List<OrderModel> get fallbackOrders {
    final now = DateTime.now();
    final first = ProductModel.fallbackProducts[0];
    final second = ProductModel.fallbackProducts[1];
    final third = ProductModel.fallbackProducts[3];
    final fourth = ProductModel.fallbackProducts[2];

    return [
      OrderModel(
        id: 'sample-order-0',
        orderNumber: '#ORD-9104',
        buyerId: 'demo-user',
        subtotal: 1200,
        deliveryFee: 60,
        discount: 0,
        totalAmount: 1260,
        paymentMethod: AppConstants.paymentMethodCod,
        paymentStatus: 'pending',
        status: OrderStatus.pending,
        deliveryAddress: AppConstants.defaultDeliveryAddress,
        recipientPhone: AppConstants.defaultCustomerPhone,
        notes: '',
        createdAt: now.subtract(const Duration(hours: 1)),
        items: [
          OrderItemModel(
            id: 'sample-item-0',
            orderId: 'sample-order-0',
            productId: fourth.id,
            shopId: fourth.shopId,
            productTitle: fourth.title,
            productImage: fourth.imageUrl,
            unitPrice: fourth.price,
            quantity: 1,
            lineTotal: fourth.price,
          ),
        ],
      ),
      OrderModel(
        id: 'sample-order-1',
        orderNumber: '#ORD-8492',
        buyerId: 'demo-user',
        subtotal: 2490,
        deliveryFee: 60,
        discount: 100,
        totalAmount: 2450,
        paymentMethod: AppConstants.paymentMethodSslCommerz,
        paymentStatus: 'paid',
        status: OrderStatus.shipped,
        deliveryAddress: AppConstants.defaultDeliveryAddress,
        recipientPhone: AppConstants.defaultCustomerPhone,
        notes: 'Voucher: BAZAR100',
        createdAt: now.subtract(const Duration(hours: 5)),
        items: [
          OrderItemModel(
            id: 'sample-item-1',
            orderId: 'sample-order-1',
            productId: first.id,
            shopId: first.shopId,
            productTitle: first.title,
            productImage: first.imageUrl,
            unitPrice: first.price,
            quantity: 1,
            lineTotal: first.price,
          ),
          OrderItemModel(
            id: 'sample-item-2',
            orderId: 'sample-order-1',
            productId: second.id,
            shopId: second.shopId,
            productTitle: second.title,
            productImage: second.imageUrl,
            unitPrice: second.price,
            quantity: 2,
            lineTotal: second.price * 2,
          ),
        ],
      ),
      OrderModel(
        id: 'sample-order-2',
        orderNumber: '#ORD-7315',
        buyerId: 'demo-user',
        subtotal: 720,
        deliveryFee: 60,
        discount: 0,
        totalAmount: 780,
        paymentMethod: AppConstants.paymentMethodCod,
        paymentStatus: 'paid',
        status: OrderStatus.delivered,
        deliveryAddress: AppConstants.defaultDeliveryAddress,
        recipientPhone: AppConstants.defaultCustomerPhone,
        notes: '',
        createdAt: now.subtract(const Duration(days: 3)),
        items: [
          OrderItemModel(
            id: 'sample-item-3',
            orderId: 'sample-order-2',
            productId: third.id,
            shopId: third.shopId,
            productTitle: third.title,
            productImage: third.imageUrl,
            unitPrice: third.price,
            quantity: 1,
            lineTotal: third.price,
          ),
        ],
      ),
    ];
  }
}
