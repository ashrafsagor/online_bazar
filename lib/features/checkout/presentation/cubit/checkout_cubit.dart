import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/models/checkout_models.dart';
import '../../data/repositories/checkout_repository.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final CheckoutRepository _repository;

  CheckoutCubit({
    required CheckoutArgs args,
    CheckoutRepository? repository,
  }) : _repository = repository ?? CheckoutRepository(),
       super(
         CheckoutState(
           status: CheckoutStatus.loading,
           items: args.items,
           isFromCart: args.isFromCart,
           voucherCode: args.voucherCode,
           discountAmount: args.discountAmount,
            customerAddress: CustomerAddressModel.fromRaw(
              fullName: AppStrings.fullNameHint,
              phone: AppConstants.defaultCustomerPhone,
              rawAddress: AppConstants.defaultDeliveryAddress,
            ),
          ),
        ) {
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final address = await _repository.fetchCustomerAddress();
    if (isClosed) return;
    emit(
      state.copyWith(
        status: CheckoutStatus.ready,
        savedProfileAddress: address,
        customerAddress: address,
        addressRevision: state.addressRevision + 1,
        clearError: true,
      ),
    );
  }

  void toggleOrderItemsExpanded() {
    emit(
      state.copyWith(
        isOrderItemsExpanded: !state.isOrderItemsExpanded,
        clearError: true,
      ),
    );
  }

  void selectPaymentMethod(String method) {
    emit(
      state.copyWith(
        selectedPaymentMethod: method,
        clearError: true,
      ),
    );
  }

  void updateOrderAddress(CustomerAddressModel updated) {
    emit(state.copyWith(customerAddress: updated, clearError: true));
  }

  void resetToSavedAddress() {
    emit(
      state.copyWith(
        customerAddress: state.savedProfileAddress,
        addressRevision: state.addressRevision + 1,
        clearError: true,
      ),
    );
  }

  Future<void> updateAddress(CustomerAddressModel updated) async {
    emit(
      state.copyWith(
        customerAddress: updated,
        addressRevision: state.addressRevision + 1,
        clearError: true,
      ),
    );
    if (updated.saveToProfile) {
      await _repository.saveCustomerAddress(updated);
    }
  }

  Future<void> placeOrder() async {
    if (state.isSubmitting || state.items.isEmpty) return;

    emit(state.copyWith(status: CheckoutStatus.submitting, clearError: true));

    // Online gateway (SSLCommerz) isn't integrated yet -> route to Order Failed screen.
    if (state.selectedPaymentMethod == AppConstants.paymentMethodSslCommerz) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: AppStrings.gatewayNotIntegratedMessage,
        ),
      );
      return;
    }

    try {
      final confirmation = await _repository.placeOrder(
        items: state.items,
        customerAddress: state.customerAddress,
        subtotal: state.subtotal,
        deliveryFee: state.deliveryFee,
        discount: state.effectiveDiscount,
        totalAmount: state.grandTotal,
        paymentMethod: state.selectedPaymentMethod,
        isFromCart: state.isFromCart,
        voucherCode: state.voucherCode,
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          status: CheckoutStatus.success,
          orderConfirmation: confirmation,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: AppStrings.unexpectedAuthError,
        ),
      );
    }
  }
}
