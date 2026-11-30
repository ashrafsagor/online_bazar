import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../data/models/checkout_models.dart';
import '../cubit/checkout_cubit.dart';
import '../cubit/checkout_state.dart';
import '../widgets/checkout_bottom_bar.dart';
import '../widgets/checkout_delivery_card.dart';
import '../widgets/checkout_order_items_card.dart';
import '../widgets/checkout_payment_card.dart';
import '../widgets/checkout_price_details_card.dart';

class CheckoutPage extends StatefulWidget {
  final CheckoutArgs args;

  const CheckoutPage({
    super.key,
    required this.args,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handlePlaceOrder(BuildContext context, CheckoutCubit cubit) {
    if (_formKey.currentState?.validate() != true) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
      AppSnackBar.showError(context, AppStrings.invalidDeliveryInfoError);
      return;
    }
    FocusScope.of(context).unfocus();
    cubit.placeOrder();
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);

    return BlocProvider(
      create: (_) => CheckoutCubit(args: widget.args),
      child: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (context, state) {
          if (state.status == CheckoutStatus.error &&
              state.errorMessage != null) {
            context.push(
              AppRoutes.orderFailed,
              extra: state.errorMessage,
            );
          } else if (state.status == CheckoutStatus.success &&
              state.orderConfirmation != null) {
            context.go(
              AppRoutes.orderConfirmation,
              extra: state.orderConfirmation,
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<CheckoutCubit>();
          final colors = context.colors;

          return Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.mobileShellMaxWidth,
                  ),
                  child: Column(
                    children: [
                      // 1. Sticky Top App Bar (Stitch Checkout Header)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p16,
                          vertical: AppSizes.p12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Material(
                              color: colors.card,
                              shape: const CircleBorder(),
                              elevation: 1,
                              child: InkWell(
                                onTap: () => context.pop(),
                                customBorder: const CircleBorder(),
                                child: SizedBox(
                                  width: AppSizes.backButtonSize,
                                  height: AppSizes.backButtonSize,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: AppSizes.iconSmall,
                                    color: colors.textLabel,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              AppStrings.checkoutTitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontSubtitle,
                                fontWeight: FontWeight.w700,
                                color: colors.textHeading,
                              ),
                            ),
                            const SizedBox(width: AppSizes.backButtonSize),
                          ],
                        ),
                      ),

                      // 2. Scrollable Checkout Sections
                      Expanded(
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : Form(
                                key: _formKey,
                                child: ListView(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSizes.p16,
                                    AppSizes.p4,
                                    AppSizes.p16,
                                    AppSizes.p24,
                                  ),
                                  children: [
                                    // Delivery & Recipient Info Card (Upazila Format + Overwrite)
                                    CheckoutDeliveryCard(
                                      key: ValueKey(
                                        'delivery-card-${state.addressRevision}',
                                      ),
                                      address: state.customerAddress,
                                      addressRevision: state.addressRevision,
                                      canReset:
                                          state.hasOverwrittenDeliveryInfo,
                                      onChanged: cubit.updateOrderAddress,
                                      onResetTap: cubit.resetToSavedAddress,
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // Order Items Review Accordion
                                    CheckoutOrderItemsCard(
                                      items: state.items,
                                      shopCount: state.shopCount,
                                      totalItemCount: state.totalItemCount,
                                      formattedSubtotal:
                                          state.formattedSubtotal,
                                      isExpanded: state.isOrderItemsExpanded,
                                      onToggleExpand:
                                          cubit.toggleOrderItemsExpanded,
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // Payment Method Selection
                                    CheckoutPaymentCard(
                                      selectedMethod:
                                          state.selectedPaymentMethod,
                                      onMethodSelected:
                                          cubit.selectPaymentMethod,
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // Price & Order Summary Card
                                    CheckoutPriceDetailsCard(state: state),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: CheckoutBottomBar(
              isSubmitting: state.isSubmitting,
              onPlaceOrderTap: () => _handlePlaceOrder(context, cubit),
            ),
          );
        },
      ),
    );
  }
}
