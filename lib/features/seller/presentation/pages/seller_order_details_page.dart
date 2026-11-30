import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/seller_models.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';

class SellerOrderDetailsPage extends StatefulWidget {
  final SellerOrderRecord record;

  const SellerOrderDetailsPage({
    super.key,
    required this.record,
  });

  @override
  State<SellerOrderDetailsPage> createState() => _SellerOrderDetailsPageState();
}

class _SellerOrderDetailsPageState extends State<SellerOrderDetailsPage> {
  final Set<String> _packedItemIds = {};

  int _stepForStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 1;
      case OrderStatus.processing:
        return 2;
      case OrderStatus.shipped:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.cancelled:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;

    return BlocProvider(
      create: (_) => SellerPortalCubit(),
      child: BlocConsumer<SellerPortalCubit, SellerPortalState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnackBar.showSuccess(context, state.feedbackMessage!);
          }
        },
        builder: (context, state) {
          final cubit = context.read<SellerPortalCubit>();
          final liveRecord = state.orders.firstWhere(
            (o) => o.order.id == widget.record.order.id,
            orElse: () => widget.record,
          );
          final order = liveRecord.order;
          final currentStep = _stepForStatus(order.status);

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
                      // Sticky App Bar
                      Container(
                        height: AppSizes.detailsAppBarHeight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => context.pop(),
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: colors.textLabel,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${AppStrings.orderReferenceLabel} ${order.orderNumber}',
                                    style: TextStyle(
                                      fontSize: AppSizes.fontSmall,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    order.formattedDate,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontMicro,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => AppSnackBar.showSuccess(
                                context,
                                AppStrings.digitalReceiptTitle,
                              ),
                              icon: Icon(
                                Icons.print_outlined,
                                color: colors.textBody,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Body Content
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(AppSizes.p16),
                          children: [
                            // 1. Fulfillment Status Stepper Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppStrings.fulfillmentStatusTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSmall,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSizes.p10,
                                          vertical: AppSizes.p4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: order.status.adaptiveBgColor(
                                            colors,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radiusFull,
                                          ),
                                        ),
                                        child: Text(
                                          order.status.label,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontMicro,
                                            fontWeight: FontWeight.w700,
                                            color: order.status
                                                .adaptiveTextColor(colors),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSizes.p16),
                                  Row(
                                    children: [
                                      _StepDot(
                                        label: AppStrings.stepAcceptedLabel,
                                        step: 1,
                                        currentStep: currentStep,
                                      ),
                                      _StepConnector(active: currentStep >= 2),
                                      _StepDot(
                                        label: AppStrings.stepPackingLabel,
                                        step: 2,
                                        currentStep: currentStep,
                                      ),
                                      _StepConnector(active: currentStep >= 3),
                                      _StepDot(
                                        label: AppStrings.stepShippedLabel,
                                        step: 3,
                                        currentStep: currentStep,
                                      ),
                                      _StepConnector(active: currentStep >= 4),
                                      _StepDot(
                                        label: AppStrings.stepDeliveredLabel,
                                        step: 4,
                                        currentStep: currentStep,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.p14),

                            // 2. Customer & Delivery Details Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        AppStrings.customerDetailsTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontSmall,
                                          fontWeight: FontWeight.w800,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(
                                                  text: order.recipientPhone,
                                                ),
                                              );
                                              AppSnackBar.showSuccess(
                                                context,
                                                order.recipientPhone,
                                              );
                                            },
                                            icon: Icon(
                                              Icons.call_outlined,
                                              size: AppSizes.iconSmall,
                                              color: colors.skyText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Text(
                                    liveRecord.customerName,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontBody,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    order.recipientPhone,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontCaption,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(AppSizes.p12),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                    ),
                                    child: Text(
                                      order.deliveryAddress,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        color: colors.textHeading,
                                      ),
                                    ),
                                  ),
                                  if (order.notes.trim().isNotEmpty) ...[
                                    const SizedBox(height: AppSizes.p10),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(
                                        AppSizes.p10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.amberSoftBg,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radius12,
                                        ),
                                      ),
                                      child: Text(
                                        '${AppStrings.customerNotePrefix} ${order.notes}',
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w600,
                                          color: colors.amberText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.p14),

                            // 3. Items to Pack Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${AppStrings.itemsToPackTitle} (${order.totalItemCount})',
                                    style: TextStyle(
                                      fontSize: AppSizes.fontSmall,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p12),
                                  ...order.items.map((item) {
                                    final checked = _packedItemIds.contains(
                                      item.id,
                                    );
                                    return Container(
                                      margin: const EdgeInsets.only(
                                        bottom: AppSizes.p10,
                                      ),
                                      padding: const EdgeInsets.all(
                                        AppSizes.p10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.surfaceSubtle,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radius12,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 52,
                                                height: 52,
                                                decoration: BoxDecoration(
                                                  color: colors.card,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppSizes.radius8,
                                                      ),
                                                ),
                                                clipBehavior: Clip.antiAlias,
                                                child:
                                                    item.productImage.isNotEmpty
                                                    ? Image.network(
                                                        item.productImage,
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (_, _, _) => Icon(
                                                              Icons
                                                                  .inventory_2_outlined,
                                                              color: colors
                                                                  .textHint,
                                                            ),
                                                      )
                                                    : Icon(
                                                        Icons
                                                            .inventory_2_outlined,
                                                        color: colors.textHint,
                                                      ),
                                              ),
                                              const SizedBox(
                                                width: AppSizes.p10,
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.productTitle,
                                                      style: TextStyle(
                                                        fontSize: AppSizes
                                                            .fontCaption,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            colors.textPrimary,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${item.formattedUnitPrice} × ${item.quantity}',
                                                      style: TextStyle(
                                                        fontSize:
                                                            AppSizes.fontXXS,
                                                        color: colors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                item.formattedLineTotal,
                                                style: TextStyle(
                                                  fontSize:
                                                      AppSizes.fontCaption,
                                                  fontWeight: FontWeight.w800,
                                                  color: colors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Material(
                                            type: MaterialType.transparency,
                                            child: CheckboxListTile(
                                              value: checked,
                                              dense: true,
                                              contentPadding: EdgeInsets.zero,
                                              activeColor: AppColors.primary,
                                              onChanged: (_) => setState(() {
                                                if (checked) {
                                                  _packedItemIds.remove(
                                                    item.id,
                                                  );
                                                } else {
                                                  _packedItemIds.add(item.id);
                                                }
                                              }),
                                              title: Text(
                                                AppStrings.itemCheckedLabel,
                                                style: TextStyle(
                                                  fontSize: AppSizes.fontXXS,
                                                  fontWeight: FontWeight.w600,
                                                  color: colors.textBody,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.p14),

                            // 4. Payment & Net Seller Earnings Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.p16),
                              decoration: BoxDecoration(
                                color: colors.card,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radius16,
                                ),
                                border: Border.all(color: colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.paymentEarningsTitle,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontSmall,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.p10),
                                  _FeeRow(
                                    label: AppStrings.itemsSubtotalLabel,
                                    value: liveRecord.formattedSubtotal,
                                  ),
                                  const SizedBox(height: AppSizes.p6),
                                  _FeeRow(
                                    label: AppStrings.marketplaceCommissionLabel,
                                    value: '-${liveRecord.formattedPlatformFee}',
                                    valueColor: AppColors.error,
                                  ),
                                  const SizedBox(height: AppSizes.p10),
                                  Container(
                                    padding: const EdgeInsets.all(AppSizes.p12),
                                    decoration: BoxDecoration(
                                      color: colors.primarySoftBg,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                      border: Border.all(
                                        color: colors.primarySoftBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppStrings.netSellerPayoutLabel,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontCaption,
                                            fontWeight: FontWeight.w800,
                                            color: colors.primaryText,
                                          ),
                                        ),
                                        Text(
                                          liveRecord.formattedNetPayout,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontSubtitle,
                                            fontWeight: FontWeight.w800,
                                            color: colors.primaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: order.status == OrderStatus.delivered ||
                    order.status == OrderStatus.cancelled
                ? null
                : Container(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border(top: BorderSide(color: colors.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Center(
                        heightFactor: 1.0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSizes.mobileShellMaxWidth,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => cubit.updateOrderStatus(
                                    order.id,
                                    OrderStatus.cancelled,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    side: BorderSide(
                                      color: AppColors.error.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                    minimumSize: const Size.fromHeight(
                                      AppSizes.buttonHeight,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    order.status == OrderStatus.pending
                                        ? AppStrings.rejectOrderButton
                                        : AppStrings.reportIssueButton,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.p12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: () {
                                    final next = switch (order.status) {
                                      OrderStatus.pending =>
                                        OrderStatus.processing,
                                      OrderStatus.processing =>
                                        OrderStatus.shipped,
                                      OrderStatus.shipped =>
                                        OrderStatus.delivered,
                                      _ => OrderStatus.delivered,
                                    };
                                    cubit.updateOrderStatus(order.id, next);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.white,
                                    elevation: 0,
                                    minimumSize: const Size.fromHeight(
                                      AppSizes.buttonHeight,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radius12,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    switch (order.status) {
                                      OrderStatus.pending =>
                                        AppStrings.acceptOrderButton,
                                      OrderStatus.processing =>
                                        AppStrings.markPackedReadyButton,
                                      OrderStatus.shipped =>
                                        AppStrings.markDeliveredButton,
                                      _ => AppStrings.markDeliveredButton,
                                    },
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final int step;
  final int currentStep;

  const _StepDot({
    required this.label,
    required this.step,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final completed = currentStep > step || currentStep == 4;
    final active = currentStep == step && currentStep < 4;

    return Column(
      children: [
        Container(
          width: AppSizes.qtyControlButtonSize,
          height: AppSizes.qtyControlButtonSize,
          decoration: BoxDecoration(
            color: completed
                ? AppColors.primary
                : active
                ? colors.surface
                : colors.surfaceMuted,
            shape: BoxShape.circle,
            border: active
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          alignment: Alignment.center,
          child: completed
              ? const Icon(
                  Icons.check_rounded,
                  size: AppSizes.p16,
                  color: AppColors.white,
                )
              : active
              ? Container(
                  width: AppSizes.p10,
                  height: AppSizes.p10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                )
              : Text(
                  step.toString(),
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
        ),
        const SizedBox(height: AppSizes.p4),
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            fontWeight: (completed || active)
                ? FontWeight.w700
                : FontWeight.w500,
            color: (completed || active)
                ? colors.primaryText
                : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool active;

  const _StepConnector({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: AppSizes.p16),
        color: active ? AppColors.primary : context.colors.surfaceMuted,
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _FeeRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            fontWeight: FontWeight.w700,
            color: valueColor ?? colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
