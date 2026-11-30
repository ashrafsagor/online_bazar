import '../../data/models/order_model.dart';

enum OrdersLoadStatus {
  initial,
  loading,
  loaded,
}

enum OrderFilterTab {
  pending,
  shipped,
  delivered,
  cancelled,
}

class OrdersState {
  final OrdersLoadStatus status;
  final List<OrderModel> allOrders;
  final OrderFilterTab selectedFilter;
  final int cartBadgeCount;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const OrdersState({
    this.status = OrdersLoadStatus.initial,
    this.allOrders = const [],
    this.selectedFilter = OrderFilterTab.pending,
    this.cartBadgeCount = 0,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  bool get isLoading => status == OrdersLoadStatus.loading;

  List<OrderModel> get filteredOrders {
    switch (selectedFilter) {
      case OrderFilterTab.pending:
        return allOrders
            .where(
              (o) =>
                  o.status == OrderStatus.pending ||
                  o.status == OrderStatus.processing,
            )
            .toList();
      case OrderFilterTab.shipped:
        return allOrders
            .where((o) => o.status == OrderStatus.shipped)
            .toList();
      case OrderFilterTab.delivered:
        return allOrders
            .where((o) => o.status == OrderStatus.delivered)
            .toList();
      case OrderFilterTab.cancelled:
        return allOrders
            .where((o) => o.status == OrderStatus.cancelled)
            .toList();
    }
  }

  int countForFilter(OrderFilterTab filter) {
    switch (filter) {
      case OrderFilterTab.pending:
        return allOrders
            .where(
              (o) =>
                  o.status == OrderStatus.pending ||
                  o.status == OrderStatus.processing,
            )
            .length;
      case OrderFilterTab.shipped:
        return allOrders.where((o) => o.status == OrderStatus.shipped).length;
      case OrderFilterTab.delivered:
        return allOrders.where((o) => o.status == OrderStatus.delivered).length;
      case OrderFilterTab.cancelled:
        return allOrders.where((o) => o.status == OrderStatus.cancelled).length;
    }
  }

  OrdersState copyWith({
    OrdersLoadStatus? status,
    List<OrderModel>? allOrders,
    OrderFilterTab? selectedFilter,
    int? cartBadgeCount,
    String? feedbackMessage,
    bool? isErrorFeedback,
    bool clearFeedback = false,
  }) {
    return OrdersState(
      status: status ?? this.status,
      allOrders: allOrders ?? this.allOrders,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      cartBadgeCount: cartBadgeCount ?? this.cartBadgeCount,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: isErrorFeedback ?? false,
    );
  }
}
