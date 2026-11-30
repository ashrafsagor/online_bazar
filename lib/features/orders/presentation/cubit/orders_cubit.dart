import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../home/data/repositories/home_repository.dart';
import '../../data/models/order_model.dart';
import '../../data/repositories/orders_repository.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repository;
  final HomeRepository _homeRepository;

  OrdersCubit({
    OrdersRepository? repository,
    HomeRepository? homeRepository,
  }) : _repository = repository ?? OrdersRepository(),
       _homeRepository = homeRepository ?? HomeRepository(),
       super(const OrdersState(status: OrdersLoadStatus.loading)) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    emit(state.copyWith(status: OrdersLoadStatus.loading, clearFeedback: true));

    final results = await Future.wait([
      _repository.fetchOrders(),
      _homeRepository.fetchCartQuantities(),
    ]);

    if (isClosed) return;

    final orders = results[0] as List<OrderModel>;
    final cartMap = results[1] as Map<String, int>;
    final cartCount = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);

    emit(
      state.copyWith(
        status: OrdersLoadStatus.loaded,
        allOrders: orders,
        cartBadgeCount: cartCount,
        clearFeedback: true,
      ),
    );
  }

  Future<void> syncCartCount() async {
    final cartMap = await _homeRepository.fetchCartQuantities();
    if (isClosed) return;
    final cartCount = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);
    emit(state.copyWith(cartBadgeCount: cartCount, clearFeedback: true));
  }

  void selectFilter(OrderFilterTab filter) {
    emit(state.copyWith(selectedFilter: filter, clearFeedback: true));
  }

  Future<void> cancelOrder(OrderModel order) async {
    final previousOrders = state.allOrders;
    final updated = previousOrders
        .map(
          (o) => (o.id == order.id || o.orderNumber == order.orderNumber)
              ? o.copyWith(status: OrderStatus.cancelled)
              : o,
        )
        .toList();

    emit(
      state.copyWith(
        allOrders: updated,
        clearFeedback: true,
      ),
    );

    final ok = await _repository.cancelOrder(
      order.id,
      orderNumber: order.orderNumber,
    );
    if (isClosed) return;

    if (ok) {
      emit(
        state.copyWith(
          allOrders: updated,
          feedbackMessage: AppStrings.orderCancelledSuccess,
        ),
      );
    } else {
      emit(
        state.copyWith(
          allOrders: previousOrders,
          feedbackMessage: AppStrings.unexpectedAuthError,
          isErrorFeedback: true,
        ),
      );
    }
  }

  Future<void> buyAgain(OrderModel order) async {
    await _repository.addOrderItemsToCart(order);
    final cartMap = await _homeRepository.fetchCartQuantities();
    if (isClosed) return;

    final cartCount = cartMap.values.fold<int>(0, (sum, qty) => sum + qty);
    emit(
      state.copyWith(
        cartBadgeCount: cartCount,
        feedbackMessage: AppStrings.itemsAddedToCartAgain,
      ),
    );
  }
}
