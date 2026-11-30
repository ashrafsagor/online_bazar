import '../../../../core/constants/app_constants.dart';
import '../../../checkout/data/models/checkout_models.dart';
import '../../../home/data/models/product_model.dart';
import '../../data/models/cart_item_model.dart';

enum CartStatus { initial, loading, loaded }

class CartState {
  final CartStatus status;
  final List<CartItemModel> items;
  final Set<String> favoriteIds;
  final String appliedVoucher;
  final double discountAmount;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const CartState({
    this.status = CartStatus.initial,
    this.items = const [],
    this.favoriteIds = const {},
    this.appliedVoucher = '',
    this.discountAmount = 0.0,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  bool get isLoading => status == CartStatus.loading;

  List<CartItemModel> get selectedItems =>
      items.where((item) => item.isSelected).toList();

  bool get isAllSelected =>
      items.isNotEmpty && items.every((item) => item.isSelected);

  int get selectedItemQuantity =>
      selectedItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get totalItemQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get selectedShopCount =>
      selectedItems.map((item) => item.product.shopName).toSet().length;

  double get subtotal =>
      selectedItems.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee =>
      selectedItems.isEmpty ? 0.0 : AppConstants.standardDeliveryFee;

  double get effectiveDiscount {
    final maxAllowed = subtotal + deliveryFee;
    return discountAmount > maxAllowed ? maxAllowed : discountAmount;
  }

  double get totalAmount {
    final total = subtotal + deliveryFee - effectiveDiscount;
    return total < 0 ? 0.0 : total;
  }

  String get formattedSubtotal => ProductModel.formatCurrency(subtotal);
  String get formattedDeliveryFee => ProductModel.formatCurrency(deliveryFee);
  String get formattedDiscount =>
      ProductModel.formatCurrency(effectiveDiscount);
  String get formattedTotalAmount => ProductModel.formatCurrency(totalAmount);

  CheckoutArgs toCheckoutArgs() {
    return CheckoutArgs(
      items: selectedItems
          .map(
            (item) => CheckoutItem(
              product: item.product,
              quantity: item.quantity,
            ),
          )
          .toList(),
      isFromCart: true,
      voucherCode: appliedVoucher.isNotEmpty ? appliedVoucher : null,
      discountAmount: effectiveDiscount,
    );
  }

  CartState copyWith({
    CartStatus? status,
    List<CartItemModel>? items,
    Set<String>? favoriteIds,
    String? appliedVoucher,
    double? discountAmount,
    String? feedbackMessage,
    bool? isErrorFeedback,
    bool clearFeedback = false,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      appliedVoucher: appliedVoucher ?? this.appliedVoucher,
      discountAmount: discountAmount ?? this.discountAmount,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: clearFeedback
          ? false
          : (isErrorFeedback ?? this.isErrorFeedback),
    );
  }
}
