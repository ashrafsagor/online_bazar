import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../home/presentation/widgets/customer_bottom_nav_bar.dart';
import '../../data/models/order_model.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/order_summary_card.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(),
      child: BlocConsumer<OrdersCubit, OrdersState>(
        listenWhen: (previous, current) =>
            previous.feedbackMessage != current.feedbackMessage &&
            current.feedbackMessage != null,
        listener: (context, state) {
          final message = state.feedbackMessage;
          if (message == null) return;
          if (state.isErrorFeedback) {
            AppSnackBar.showError(context, message);
          } else {
            AppSnackBar.showSuccess(context, message);
          }
        },
        builder: (context, state) {
          AppStrings.of(context);
          final cubit = context.read<OrdersCubit>();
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
                      // Top Header
                      _OrdersAppBar(
                        cartCount: state.cartBadgeCount,
                        onBackTap: () => _navigateHome(context),
                        onCartTap: () async {
                          await context.push(AppRoutes.cart);
                          if (context.mounted) {
                            cubit.syncCartCount();
                          }
                        },
                      ),

                      // Status Filter Pills
                      Container(
                        width: double.infinity,
                        color: colors.surface,
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.p16,
                          AppSizes.p8,
                          AppSizes.p16,
                          AppSizes.p12,
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: OrderFilterTab.values.map((tab) {
                              final isSelected = state.selectedFilter == tab;
                              final count = state.countForFilter(tab);
                              final label = _filterLabel(tab);
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSizes.p8,
                                ),
                                child: Material(
                                  color: isSelected
                                      ? AppColors.primary
                                      : colors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusFull,
                                  ),
                                  child: InkWell(
                                    onTap: () => cubit.selectFilter(tab),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusFull,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSizes.p14,
                                        vertical: AppSizes.p8,
                                      ),
                                      child: Text(
                                        '$label ($count)',
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.white
                                              : colors.textBody,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      Divider(height: 1, color: colors.border),

                      // Orders List
                      Expanded(
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : state.filteredOrders.isEmpty
                            ? _EmptyOrdersView(
                                onExploreTap: () => _navigateHome(context),
                              )
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: cubit.loadOrders,
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  itemCount: state.filteredOrders.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: AppSizes.p12),
                                  itemBuilder: (context, index) {
                                    final order = state.filteredOrders[index];
                                    return OrderSummaryCard(
                                      order: order,
                                      onTrackTap: () => context.push(
                                        AppRoutes.trackDelivery,
                                        extra: order,
                                      ),
                                      onCancelTap: () => _confirmCancelOrder(
                                        context,
                                        cubit,
                                        order,
                                      ),
                                      onBuyAgainTap: () => cubit.buyAgain(order),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: CustomerBottomNavBar(
              currentIndex: 3,
              cartBadgeCount: state.cartBadgeCount,
              onTap: (index) async {
                if (index == 0) {
                  _navigateHome(context);
                  return;
                }
                if (index == 1 || index == 2) {
                  await context.push(AppRoutes.cart);
                  if (context.mounted) {
                    cubit.syncCartCount();
                  }
                  return;
                }
                if (index == 4) {
                  await context.push(AppRoutes.account);
                  if (context.mounted) {
                    cubit.syncCartCount();
                  }
                }
              },
            ),
          );
        },
      ),
    );
  }

  String _filterLabel(OrderFilterTab tab) {
    switch (tab) {
      case OrderFilterTab.pending:
        return AppStrings.orderStatusPending;
      case OrderFilterTab.shipped:
        return AppStrings.orderStatusShipped;
      case OrderFilterTab.delivered:
        return AppStrings.orderFilterDelivered;
      case OrderFilterTab.cancelled:
        return AppStrings.orderFilterCancelled;
    }
  }

  void _navigateHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _confirmCancelOrder(
    BuildContext context,
    OrdersCubit cubit,
    OrderModel order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.colors;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius16),
          ),
          title: Text(
            AppStrings.cancelOrderConfirmTitle,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          content: Text(
            AppStrings.cancelOrderConfirmMessage,
            style: TextStyle(
              fontSize: AppSizes.fontCaption,
              color: colors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                AppStrings.keepOrderButton,
                style: TextStyle(color: colors.textBody),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
                elevation: 0,
              ),
              child: Text(AppStrings.cancelOrderButton),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      cubit.cancelOrder(order);
    }
  }
}

class _OrdersAppBar extends StatelessWidget {
  final int cartCount;
  final VoidCallback onBackTap;
  final VoidCallback onCartTap;

  const _OrdersAppBar({
    required this.cartCount,
    required this.onBackTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p8,
        AppSizes.p8,
        AppSizes.p8,
        AppSizes.p4,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: colors.textLabel,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.myOrdersTitle,
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  AppStrings.myOrdersSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXS,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: onCartTap,
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  color: colors.textBody,
                ),
              ),
              if (cartCount > 0)
                Positioned(
                  top: AppSizes.p6,
                  right: AppSizes.p6,
                  child: IgnorePointer(
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: AppSizes.notificationBadgeSize,
                        minHeight: AppSizes.notificationBadgeSize,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p2,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.surface, width: 1.5),
                      ),
                      child: Text(
                        cartCount > 99 ? '99+' : cartCount.toString(),
                        style: const TextStyle(
                          fontSize: AppSizes.fontMicro,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyOrdersView extends StatelessWidget {
  final VoidCallback onExploreTap;

  const _EmptyOrdersView({required this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.authLogoBoxSize,
              height: AppSizes.authLogoBoxSize,
              decoration: BoxDecoration(
                color: colors.primarySoftBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: AppSizes.iconMedium,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            Text(
              AppStrings.emptyOrdersTitle,
              style: TextStyle(
                fontSize: AppSizes.fontSubtitle,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              AppStrings.emptyOrdersSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p20),
            ElevatedButton(
              onPressed: onExploreTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p24,
                  vertical: AppSizes.p12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius12),
                ),
              ),
              child: Text(
                AppStrings.exploreMarketplaceButton,
                style: const TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
