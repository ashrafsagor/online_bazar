import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repositories/orders_repository.dart';
import '../models/checkout_models.dart';

class CheckoutRepository {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  Future<CustomerAddressModel> fetchCustomerAddress() async {
    final user = SupabaseConfig.currentUser;
    final defaultName =
        (user?.userMetadata?[AppConstants.metaFullNameKey] as String?)
                ?.trim()
                .isNotEmpty ==
            true
        ? user!.userMetadata![AppConstants.metaFullNameKey] as String
        : AppStrings.fullNameHint;

    if (!SupabaseConfig.isInitialized || user == null) {
      return CustomerAddressModel.fromRaw(
        fullName: defaultName,
        phone: AppConstants.defaultCustomerPhone,
        rawAddress: AppConstants.defaultDeliveryAddress,
      );
    }

    try {
      final response = await SupabaseConfig.client
          .from(AppConstants.profilesTable)
          .select(
            '${AppConstants.colFullName}, ${AppConstants.colPhone}, ${AppConstants.colAddress}',
          )
          .eq(AppConstants.colId, user.id)
          .maybeSingle();

      if (response == null) {
        return CustomerAddressModel.fromRaw(
          fullName: defaultName,
          phone: AppConstants.defaultCustomerPhone,
          rawAddress: AppConstants.defaultDeliveryAddress,
          saveToProfile: true,
        );
      }

      final rawName = (response[AppConstants.colFullName] as String?)?.trim() ?? '';
      final rawPhone = (response[AppConstants.colPhone] as String?)?.trim() ?? '';
      final rawAddress = (response[AppConstants.colAddress] as String?)?.trim() ?? '';

      final name = rawName.isNotEmpty ? rawName : defaultName;
      final phone = rawPhone.isNotEmpty
          ? rawPhone
          : AppConstants.defaultCustomerPhone;
      final address = rawAddress.isNotEmpty
          ? rawAddress
          : AppConstants.defaultDeliveryAddress;

      return CustomerAddressModel.fromRaw(
        fullName: name,
        phone: phone,
        rawAddress: address,
        saveToProfile: rawPhone.isEmpty || rawAddress.isEmpty,
      );
    } catch (e) {
      debugPrint('CheckoutRepository.fetchCustomerAddress error: $e');
      return CustomerAddressModel.fromRaw(
        fullName: defaultName,
        phone: AppConstants.defaultCustomerPhone,
        rawAddress: AppConstants.defaultDeliveryAddress,
      );
    }
  }

  Future<void> _ensureProfileRowExists(CustomerAddressModel fallbackInfo) async {
    final user = SupabaseConfig.currentUser;
    if (!SupabaseConfig.isInitialized || user == null) return;

    try {
      final existing = await SupabaseConfig.client
          .from(AppConstants.profilesTable)
          .select(AppConstants.colId)
          .eq(AppConstants.colId, user.id)
          .maybeSingle();

      if (existing == null) {
        await SupabaseConfig.client.from(AppConstants.profilesTable).insert({
          AppConstants.colId: user.id,
          AppConstants.colEmail: user.email ?? '',
          AppConstants.colFullName: fallbackInfo.fullName,
          AppConstants.colPhone: fallbackInfo.phone,
          AppConstants.colAddress: fallbackInfo.address,
        });
      }
    } catch (e) {
      debugPrint('CheckoutRepository._ensureProfileRowExists error: $e');
    }
  }

  Future<void> saveCustomerAddress(CustomerAddressModel addressModel) async {
    final user = SupabaseConfig.currentUser;
    if (!SupabaseConfig.isInitialized || user == null) return;

    try {
      await SupabaseConfig.client.from(AppConstants.profilesTable).upsert({
        AppConstants.colId: user.id,
        AppConstants.colEmail: user.email ?? '',
        AppConstants.colFullName: addressModel.fullName,
        AppConstants.colPhone: addressModel.phone,
        AppConstants.colAddress: addressModel.address,
      });
    } catch (e) {
      debugPrint('CheckoutRepository.saveCustomerAddress error: $e');
    }
  }

  Future<OrderConfirmationModel> placeOrder({
    required List<CheckoutItem> items,
    required CustomerAddressModel customerAddress,
    required double subtotal,
    required double deliveryFee,
    required double discount,
    required double totalAmount,
    required String paymentMethod,
    required bool isFromCart,
    String? voucherCode,
  }) async {
    final orderNumber = _generateOrderNumber();
    final totalQuantity = items.fold<int>(0, (sum, i) => sum + i.quantity);
    final user = SupabaseConfig.currentUser;

    if (!SupabaseConfig.isInitialized || user == null) {
      final offlineOrder = _buildLocalOrder(
        orderId: orderNumber,
        orderNumber: orderNumber,
        buyerId: 'guest',
        items: items,
        customerAddress: customerAddress,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        discount: discount,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        voucherCode: voucherCode,
      );
      OrdersRepository.recordSessionOrder(offlineOrder);
      return OrderConfirmationModel(
        orderNumber: orderNumber,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        itemCount: totalQuantity,
        order: offlineOrder,
      );
    }

    // Persist overwritten info to profile only if requested; otherwise ensure FK profile row exists.
    if (customerAddress.saveToProfile) {
      await saveCustomerAddress(customerAddress);
    } else {
      await _ensureProfileRowExists(customerAddress);
    }

    final firstShopId = items.isNotEmpty && items.first.product.shopId.isNotEmpty
        ? items.first.product.shopId
        : null;

    String orderId = '';
    try {
      orderId = await _insertOrderRow(
        orderNumber: orderNumber,
        buyerId: user.id,
        shopId: firstShopId,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        discount: discount,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        customerAddress: customerAddress,
        voucherCode: voucherCode,
      );
    } catch (e) {
      debugPrint('CheckoutRepository.placeOrder primary insert error: $e');
      // Fallback: retry without optional shop_id FK in case demo shop wasn't seeded.
      try {
        orderId = await _insertOrderRow(
          orderNumber: orderNumber,
          buyerId: user.id,
          shopId: null,
          subtotal: subtotal,
          deliveryFee: deliveryFee,
          discount: discount,
          totalAmount: totalAmount,
          paymentMethod: paymentMethod,
          customerAddress: customerAddress,
          voucherCode: voucherCode,
        );
      } catch (retryError) {
        debugPrint(
          'CheckoutRepository.placeOrder fallback insert error: $retryError',
        );
      }
    }

    if (orderId.isNotEmpty) {
      try {
        final productUuids = items
            .map((e) => e.product.id)
            .where(_uuidPattern.hasMatch)
            .toSet()
            .toList();
        final Map<String, Map<String, String?>> productOwners = {};
        if (productUuids.isNotEmpty) {
          try {
            final rows = await SupabaseConfig.client
                .from(AppConstants.productsTable)
                .select(
                  '${AppConstants.colId}, ${AppConstants.colSellerId}, ${AppConstants.colShopId}',
                )
                .inFilter(AppConstants.colId, productUuids);
            for (final row in List<Map<String, dynamic>>.from(rows as List)) {
              final pid = row[AppConstants.colId]?.toString() ?? '';
              if (pid.isNotEmpty) {
                productOwners[pid] = {
                  AppConstants.colSellerId:
                      row[AppConstants.colSellerId]?.toString(),
                  AppConstants.colShopId:
                      row[AppConstants.colShopId]?.toString(),
                };
              }
            }
          } catch (lookupError) {
            debugPrint(
              'CheckoutRepository.productOwners lookup error: $lookupError',
            );
          }
        }

        final orderItemsPayload = items.map((item) {
          final ownerInfo = productOwners[item.product.id];
          final resolvedShopId = item.product.shopId.isNotEmpty
              ? item.product.shopId
              : (ownerInfo?[AppConstants.colShopId] ?? '');
          final resolvedSellerId = ownerInfo?[AppConstants.colSellerId];

          return {
            AppConstants.colOrderId: orderId,
            AppConstants.colProductId: _uuidPattern.hasMatch(item.product.id)
                ? item.product.id
                : null,
            AppConstants.colShopId: _uuidPattern.hasMatch(resolvedShopId)
                ? resolvedShopId
                : null,
            AppConstants.colSellerId:
                resolvedSellerId != null && _uuidPattern.hasMatch(resolvedSellerId)
                ? resolvedSellerId
                : null,
            AppConstants.colProductTitle: item.product.title,
            AppConstants.colProductImage: item.product.imageUrl,
            AppConstants.colUnitPrice: item.product.price,
            AppConstants.colQuantity: item.quantity,
            AppConstants.colLineTotal: item.lineTotal,
          };
        }).toList();

        await SupabaseConfig.client
            .from(AppConstants.orderItemsTable)
            .insert(orderItemsPayload);
      } catch (e) {
        debugPrint('CheckoutRepository.orderItems primary insert error: $e');
        try {
          final fallbackItemsPayload = items.map((item) {
            return {
              AppConstants.colOrderId: orderId,
              AppConstants.colProductId: null,
              AppConstants.colShopId: null,
              AppConstants.colProductTitle: item.product.title,
              AppConstants.colProductImage: item.product.imageUrl,
              AppConstants.colUnitPrice: item.product.price,
              AppConstants.colQuantity: item.quantity,
              AppConstants.colLineTotal: item.lineTotal,
            };
          }).toList();

          await SupabaseConfig.client
              .from(AppConstants.orderItemsTable)
              .insert(fallbackItemsPayload);
        } catch (retryItemsError) {
          debugPrint(
            'CheckoutRepository.orderItems fallback error: $retryItemsError',
          );
        }
      }
    }

    if (isFromCart) {
      final productIds = items.map((e) => e.product.id).toList();
      for (final productId in productIds) {
        HomeRepository.sessionCartQuantities.remove(productId);
        try {
          await SupabaseConfig.client
              .from(AppConstants.cartItemsTable)
              .delete()
              .eq(AppConstants.colUserId, user.id)
              .eq(AppConstants.colProductId, productId);
        } catch (e) {
          debugPrint('CheckoutRepository.clearCart error: $e');
        }
      }
    }

    final placedOrder = _buildLocalOrder(
      orderId: orderId.isNotEmpty ? orderId : orderNumber,
      orderNumber: orderNumber,
      buyerId: user.id,
      items: items,
      customerAddress: customerAddress,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      voucherCode: voucherCode,
    );
    OrdersRepository.recordSessionOrder(placedOrder);

    return OrderConfirmationModel(
      orderNumber: orderNumber,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      itemCount: totalQuantity,
      order: placedOrder,
    );
  }

  OrderModel _buildLocalOrder({
    required String orderId,
    required String orderNumber,
    required String buyerId,
    required List<CheckoutItem> items,
    required CustomerAddressModel customerAddress,
    required double subtotal,
    required double deliveryFee,
    required double discount,
    required double totalAmount,
    required String paymentMethod,
    String? voucherCode,
  }) {
    final mappedItems = items.asMap().entries.map((entry) {
      final item = entry.value;
      return OrderItemModel(
        id: '${orderId}_${entry.key}',
        orderId: orderId,
        productId: item.product.id,
        shopId: item.product.shopId,
        productTitle: item.product.title,
        productImage: item.product.imageUrl,
        unitPrice: item.product.price,
        quantity: item.quantity,
        lineTotal: item.lineTotal,
      );
    }).toList();

    return OrderModel(
      id: orderId,
      orderNumber: orderNumber,
      buyerId: buyerId,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus:
          paymentMethod == AppConstants.paymentMethodCod ? 'pending' : 'paid',
      status: OrderStatus.pending,
      deliveryAddress: customerAddress.address,
      recipientPhone: customerAddress.phone,
      notes: _buildOrderNotes(customerAddress, voucherCode),
      createdAt: DateTime.now(),
      items: mappedItems,
    );
  }

  String _buildOrderNotes(
    CustomerAddressModel customerAddress,
    String? voucherCode, {
    bool includeRecipientName = false,
  }) {
    final parts = <String>[
      if (includeRecipientName && customerAddress.fullName.trim().isNotEmpty)
        'Recipient: ${customerAddress.fullName.trim()}',
      if (customerAddress.deliveryNote.trim().isNotEmpty)
        customerAddress.deliveryNote.trim(),
      if (voucherCode != null && voucherCode.trim().isNotEmpty)
        'Voucher: ${voucherCode.trim()}',
    ];
    return parts.join(' | ');
  }

  Future<String> _insertOrderRow({
    required String orderNumber,
    required String buyerId,
    required String? shopId,
    required double subtotal,
    required double deliveryFee,
    required double discount,
    required double totalAmount,
    required String paymentMethod,
    required CustomerAddressModel customerAddress,
    String? voucherCode,
  }) async {
    final basePayload = <String, dynamic>{
      AppConstants.colOrderNumber: orderNumber,
      AppConstants.colBuyerId: buyerId,
      AppConstants.colShopId: shopId,
      AppConstants.colSubtotal: subtotal,
      AppConstants.colDeliveryFee: deliveryFee,
      AppConstants.colDiscount: discount,
      AppConstants.colTotalAmount: totalAmount,
      AppConstants.colPaymentMethod: paymentMethod,
      AppConstants.colPaymentStatus:
          paymentMethod == AppConstants.paymentMethodCod ? 'pending' : 'paid',
      AppConstants.colStatus: 'pending',
      AppConstants.colDeliveryAddress: customerAddress.address,
      AppConstants.colRecipientPhone: customerAddress.phone,
      AppConstants.colNotes: _buildOrderNotes(customerAddress, voucherCode),
    };

    try {
      final insertedOrder = await SupabaseConfig.client
          .from(AppConstants.ordersTable)
          .insert({
            ...basePayload,
            AppConstants.colRecipientName: customerAddress.fullName.trim(),
          })
          .select(AppConstants.colId)
          .single();
      return (insertedOrder[AppConstants.colId] ?? '').toString();
    } catch (e) {
      debugPrint(
        'CheckoutRepository._insertOrderRow recipient_name fallback: $e',
      );
      final insertedOrder = await SupabaseConfig.client
          .from(AppConstants.ordersTable)
          .insert({
            ...basePayload,
            AppConstants.colNotes: _buildOrderNotes(
              customerAddress,
              voucherCode,
              includeRecipientName: true,
            ),
          })
          .select(AppConstants.colId)
          .single();
      return (insertedOrder[AppConstants.colId] ?? '').toString();
    }
  }

  String _generateOrderNumber() {
    final random = Random();
    final suffix = 1000 + random.nextInt(9000);
    return '#ORD-$suffix';
  }
}
