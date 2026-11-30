import 'package:flutter/foundation.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../models/order_model.dart';

class OrdersRepository {
  static final List<OrderModel> sessionOrders = [];
  static final RegExp _uuidPattern = RegExp(r'^[0-9a-fA-F-]{36}$');

  static void recordSessionOrder(OrderModel order) {
    sessionOrders.removeWhere((o) => o.orderNumber == order.orderNumber);
    sessionOrders.insert(0, order);
  }

  static void clearSession() {
    sessionOrders.clear();
  }

  Future<List<OrderModel>> fetchOrders() async {
    final user = SupabaseConfig.currentUser;
    if (!SupabaseConfig.isInitialized || user == null) {
      if (sessionOrders.isNotEmpty) {
        return List<OrderModel>.from(sessionOrders);
      }
      return OrderModel.fallbackOrders;
    }

    final userSessionOrders =
        sessionOrders.where((o) => o.buyerId == user.id).toList();

    try {
      final ordersResponse = await SupabaseConfig.client
          .from(AppConstants.ordersTable)
          .select()
          .eq(AppConstants.colBuyerId, user.id)
          .order(AppConstants.colCreatedAt, ascending: false);

      final orderRows = List<Map<String, dynamic>>.from(ordersResponse as List);
      if (orderRows.isEmpty) {
        return userSessionOrders;
      }

      final orderIds = orderRows
          .map((row) => (row[AppConstants.colId] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toList();

      final Map<String, List<OrderItemModel>> itemsByOrderId = {};
      if (orderIds.isNotEmpty) {
        final itemsResponse = await SupabaseConfig.client
            .from(AppConstants.orderItemsTable)
            .select()
            .inFilter(AppConstants.colOrderId, orderIds);

        final itemRows = List<Map<String, dynamic>>.from(itemsResponse as List);
        for (final row in itemRows) {
          final item = OrderItemModel.fromMap(row);
          itemsByOrderId.putIfAbsent(item.orderId, () => []).add(item);
        }
      }

      final fetched = orderRows.map((row) {
        final id = (row[AppConstants.colId] ?? '').toString();
        return OrderModel.fromMap(
          row,
          items: itemsByOrderId[id] ?? const [],
        );
      }).toList();

      // Merge any newly created session orders not yet returned by DB.
      for (final local in userSessionOrders.reversed) {
        if (!fetched.any((o) => o.orderNumber == local.orderNumber)) {
          fetched.insert(0, local);
        }
      }

      return fetched;
    } catch (e) {
      debugPrint('OrdersRepository.fetchOrders error: $e');
      return userSessionOrders;
    }
  }

  Future<bool> cancelOrder(String orderId, {String? orderNumber}) async {
    for (var i = 0; i < sessionOrders.length; i++) {
      final matches = sessionOrders[i].id == orderId ||
          (orderNumber != null &&
              orderNumber.isNotEmpty &&
              sessionOrders[i].orderNumber == orderNumber);
      if (matches) {
        sessionOrders[i] = sessionOrders[i].copyWith(
          status: OrderStatus.cancelled,
        );
      }
    }

    final user = SupabaseConfig.currentUser;
    if (!SupabaseConfig.isInitialized || user == null) return true;

    try {
      final payload = {
        AppConstants.colStatus: OrderStatus.cancelled.dbValue,
        AppConstants.colUpdatedAt: DateTime.now().toIso8601String(),
      };

      Map<String, dynamic>? updated;
      if (_uuidPattern.hasMatch(orderId)) {
        updated = await SupabaseConfig.client
            .from(AppConstants.ordersTable)
            .update(payload)
            .eq(AppConstants.colId, orderId)
            .eq(AppConstants.colBuyerId, user.id)
            .select(AppConstants.colId)
            .maybeSingle();
      } else if (orderNumber != null && orderNumber.isNotEmpty) {
        updated = await SupabaseConfig.client
            .from(AppConstants.ordersTable)
            .update(payload)
            .eq(AppConstants.colOrderNumber, orderNumber)
            .eq(AppConstants.colBuyerId, user.id)
            .select(AppConstants.colId)
            .maybeSingle();
      }

      if (updated != null) return true;

      // Fallback match by orderNumber even if id lookup missed
      if (orderNumber != null && orderNumber.isNotEmpty) {
        final byNumber = await SupabaseConfig.client
            .from(AppConstants.ordersTable)
            .update(payload)
            .eq(AppConstants.colOrderNumber, orderNumber)
            .eq(AppConstants.colBuyerId, user.id)
            .select(AppConstants.colId)
            .maybeSingle();
        return byNumber != null;
      }
      return false;
    } catch (e) {
      debugPrint('OrdersRepository.cancelOrder error: $e');
      return false;
    }
  }

  Future<void> addOrderItemsToCart(OrderModel order) async {
    final homeRepo = HomeRepository();
    final existingCart = await homeRepo.fetchCartQuantities();

    for (final item in order.items) {
      if (item.productId.isEmpty) continue;
      final newQty = (existingCart[item.productId] ?? 0) + item.quantity;
      existingCart[item.productId] = newQty;
      await homeRepo.upsertCartItem(
        productId: item.productId,
        quantity: newQty,
      );
    }
  }
}
