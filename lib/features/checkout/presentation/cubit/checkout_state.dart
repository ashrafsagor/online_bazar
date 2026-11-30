import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/product_model.dart';
import '../../data/models/checkout_models.dart';

enum CheckoutStatus { initial, loading, ready, submitting, success, error }

class CheckoutState {
  final CheckoutStatus status;
  final List<CheckoutItem> items;
  final bool isFromCart;
  final CustomerAddressModel savedProfileAddress;
  final CustomerAddressModel customerAddress;
  final int addressRevision;
  final String selectedPaymentMethod;
  final bool isOrderItemsExpanded;
  final String? voucherCode;
  final double discountAmount;
  final OrderConfirmationModel? orderConfirmation;
  final String? errorMessage;

  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.items = const [],
    this.isFromCart = false,
    CustomerAddressModel? savedProfileAddress,
    required this.customerAddress,
    this.addressRevision = 0,
    this.selectedPaymentMethod = AppConstants.paymentMethodCod,
    this.isOrderItemsExpanded = true,
    this.voucherCode,
    this.discountAmount = 0.0,
    this.orderConfirmation,
    this.errorMessage,
  }) : savedProfileAddress = savedProfileAddress ?? customerAddress;

  bool get isLoading => status == CheckoutStatus.loading;
  bool get isSubmitting => status == CheckoutStatus.submitting;
  bool get isSuccess => status == CheckoutStatus.success;
  bool get hasOverwrittenDeliveryInfo =>
      !customerAddress.sameDetailsAs(savedProfileAddress);

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get shopCount =>
      items.map((item) => item.product.shopName).toSet().length;

  double get subtotal =>
      items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee =>
      items.isEmpty ? 0.0 : AppConstants.standardDeliveryFee;

  double get effectiveDiscount {
    final maxAllowed = subtotal + deliveryFee;
    return discountAmount > maxAllowed ? maxAllowed : discountAmount;
  }

  double get grandTotal {
    final total = subtotal + deliveryFee - effectiveDiscount;
    return total < 0 ? 0.0 : total;
  }

  String get formattedSubtotal => ProductModel.formatCurrency(subtotal);
  String get formattedDeliveryFee => ProductModel.formatCurrency(deliveryFee);
  String get formattedDiscount =>
      ProductModel.formatCurrency(effectiveDiscount);
  String get formattedGrandTotal => ProductModel.formatCurrency(grandTotal);

  CheckoutState copyWith({
    CheckoutStatus? status,
    List<CheckoutItem>? items,
    bool? isFromCart,
    CustomerAddressModel? savedProfileAddress,
    CustomerAddressModel? customerAddress,
    int? addressRevision,
    String? selectedPaymentMethod,
    bool? isOrderItemsExpanded,
    String? voucherCode,
    double? discountAmount,
    OrderConfirmationModel? orderConfirmation,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      items: items ?? this.items,
      isFromCart: isFromCart ?? this.isFromCart,
      savedProfileAddress: savedProfileAddress ?? this.savedProfileAddress,
      customerAddress: customerAddress ?? this.customerAddress,
      addressRevision: addressRevision ?? this.addressRevision,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      isOrderItemsExpanded: isOrderItemsExpanded ?? this.isOrderItemsExpanded,
      voucherCode: voucherCode ?? this.voucherCode,
      discountAmount: discountAmount ?? this.discountAmount,
      orderConfirmation: orderConfirmation ?? this.orderConfirmation,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
