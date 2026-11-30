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
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_bottom_bar.dart';
import '../widgets/cart_coupon_box.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary_card.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _navigateBackOrHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    return BlocProvider(
      create: (_) => CartCubit(),
      child: BlocConsumer<CartCubit, CartState>(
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
          final cubit = context.read<CartCubit>();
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
                      // 1. Sticky Top App Bar (Stitch Cart Header)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                          vertical: AppSizes.p10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => _navigateBackOrHome(context),
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: colors.textLabel,
                              ),
                            ),
                            Text(
                              AppStrings.cartTitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontBody,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: state.items.isEmpty
                                  ? null
                                  : cubit.clearAll,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: AppSizes.p16,
                              ),
                              label: Text(AppStrings.clearAllLabel),
                              style: TextButton.styleFrom(
                                foregroundColor: colors.textSecondary,
                                textStyle: const TextStyle(
                                  fontSize: AppSizes.fontCaption,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2. Cart Content
                      Expanded(
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              )
                            : state.items.isEmpty
                            ? _EmptyCartView(
                                onBrowseTap: () => _navigateBackOrHome(context),
                              )
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: cubit.loadCart,
                                child: ListView(
                                  padding: const EdgeInsets.all(AppSizes.p16),
                                  children: [
                                    // Select All Bar
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: AppSizes.p24,
                                          height: AppSizes.p24,
                                          child: Checkbox(
                                            value: state.isAllSelected,
                                            onChanged: (_) =>
                                                cubit.toggleSelectAll(),
                                            activeColor: AppColors.primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppSizes.radius4,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSizes.p8),
                                        GestureDetector(
                                          onTap: cubit.toggleSelectAll,
                                          child: Text(
                                            '${AppStrings.selectAllLabel} (${state.items.length})',
                                            style: TextStyle(
                                              fontSize: AppSizes.fontCaption,
                                              fontWeight: FontWeight.w700,
                                              color: colors.textLabel,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSizes.p12),

                                    // Cart Item Cards
                                    ...state.items.map(
                                      (item) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSizes.p12,
                                        ),
                                        child: CartItemCard(
                                          item: item,
                                          isFavorite: state.favoriteIds
                                              .contains(item.product.id),
                                          onToggleSelect: () =>
                                              cubit.toggleItemSelection(
                                                item.product.id,
                                              ),
                                          onIncrement: () =>
                                              cubit.incrementQuantity(
                                                item.product.id,
                                              ),
                                          onDecrement: () =>
                                              cubit.decrementQuantity(
                                                item.product.id,
                                              ),
                                          onToggleFavorite: () =>
                                              cubit.toggleFavorite(
                                                item.product.id,
                                              ),
                                          onRemove: () => cubit.removeItem(
                                            item.product.id,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.p4),

                                    // Coupon / Voucher Input Box
                                    CartCouponBox(
                                      controller: _couponController,
                                      onApplyTap: () => cubit.applyVoucher(
                                        _couponController.text,
                                      ),
                                    ),
                                    const SizedBox(height: AppSizes.p16),

                                    // Cart Summary Card
                                    CartSummaryCard(state: state),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.items.isNotEmpty)
                  CartBottomBar(
                    formattedTotal: state.formattedTotalAmount,
                    selectedCount: state.selectedItemQuantity,
                    enabled: state.selectedItems.isNotEmpty,
                    onProceedTap: () async {
                      if (state.selectedItems.isEmpty) {
                        AppSnackBar.showError(
                          context,
                          AppStrings.selectAtLeastOneItemError,
                        );
                        return;
                      }
                      await context.push(
                        AppRoutes.checkout,
                        extra: state.toCheckoutArgs(),
                      );
                      if (context.mounted) {
                        cubit.loadCart();
                      }
                    },
                  ),
                CustomerBottomNavBar(
                  currentIndex: 1,
                  cartBadgeCount: state.totalItemQuantity,
                  onTap: (index) async {
                    if (index == 0) {
                      context.go(AppRoutes.home);
                      return;
                    }
                    if (index == 3) {
                      await context.push(AppRoutes.orders);
                      if (context.mounted) {
                        cubit.loadCart();
                      }
                      return;
                    }
                    if (index == 4) {
                      await context.push(AppRoutes.account);
                      if (context.mounted) {
                        cubit.loadCart();
                      }
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  final VoidCallback onBrowseTap;

  const _EmptyCartView({required this.onBrowseTap});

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
                Icons.shopping_cart_outlined,
                size: AppSizes.iconMedium,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            Text(
              AppStrings.emptyCartTitle,
              style: TextStyle(
                fontSize: AppSizes.fontSubtitle,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              AppStrings.emptyCartSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.p20),
            ElevatedButton(
              onPressed: onBrowseTap,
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
                AppStrings.startShoppingButton,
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
