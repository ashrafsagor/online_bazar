import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../home/presentation/widgets/home_search_bar.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/models/seller_models.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_bottom_nav_bar.dart';
import '../widgets/seller_nav_helper.dart';
import '../widgets/seller_order_card.dart';

class SellerOrdersPage extends StatefulWidget {
  const SellerOrdersPage({super.key});

  @override
  State<SellerOrdersPage> createState() => _SellerOrdersPageState();
}

class _SellerOrdersPageState extends State<SellerOrdersPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _filterLabel(SellerOrderFilter filter) {
    switch (filter) {
      case SellerOrderFilter.all:
        return AppStrings.orderFilterAll;
      case SellerOrderFilter.pending:
        return AppStrings.orderStatusNewTab;
      case SellerOrderFilter.processing:
        return AppStrings.orderStatusProcessing;
      case SellerOrderFilter.shipped:
        return AppStrings.orderStatusShipped;
      case SellerOrderFilter.delivered:
        return AppStrings.orderFilterDelivered;
      case SellerOrderFilter.cancelled:
        return AppStrings.orderFilterCancelled;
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
          final filtered = state.filteredOrders;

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
                      // Sticky Top Header + Filters
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.p16,
                          AppSizes.p12,
                          AppSizes.p16,
                          AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.storeOrdersTitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontSubtitle,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              AppStrings.storeOrdersSubtitle,
                              style: TextStyle(
                                fontSize: AppSizes.fontXXS,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSizes.p12),
                            HomeSearchBar(
                              controller: _searchController,
                              hintText: '#OB-2481 / Phone...',
                              onChanged: cubit.setOrderSearchQuery,
                              onClear: () {
                                _searchController.clear();
                                cubit.setOrderSearchQuery('');
                              },
                            ),
                            const SizedBox(height: AppSizes.p10),
                            SizedBox(
                              height: AppSizes.qtyControlButtonSize + 4,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: SellerOrderFilter.values.map((filter) {
                                  final selected = state.orderFilter == filter;
                                  final count = state.countOrdersForFilter(
                                    filter,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSizes.p8,
                                    ),
                                    child: ChoiceChip(
                                      selected: selected,
                                      label: Text(
                                        '${_filterLabel(filter)} ($count)',
                                      ),
                                      onSelected: (_) =>
                                          cubit.setOrderFilter(filter),
                                      selectedColor: AppColors.primary,
                                      backgroundColor: colors.surfaceSubtle,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primary
                                            : colors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.white
                                            : colors.textBody,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Body List
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: cubit.loadPortalData,
                          child: ListView(
                            padding: const EdgeInsets.all(AppSizes.p16),
                            children: [
                              // Courier Express Cutoff Banner
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.p12,
                                  vertical: AppSizes.p10,
                                ),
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
                                  children: [
                                    const Icon(
                                      Icons.local_shipping_outlined,
                                      size: AppSizes.iconXS,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: AppSizes.p8),
                                    Expanded(
                                      child: Text(
                                        AppStrings.courierCutoffBanner,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontCaption,
                                          fontWeight: FontWeight.w700,
                                          color: colors.primaryText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSizes.p14),

                              if (filtered.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(AppSizes.p24),
                                  decoration: BoxDecoration(
                                    color: colors.card,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius16,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.receipt_long_outlined,
                                        size: AppSizes.iconLarge,
                                        color: colors.textHint,
                                      ),
                                      const SizedBox(height: AppSizes.p10),
                                      Text(
                                        AppStrings.emptyOrdersTitle,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontBody,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ...filtered.map(
                                  (record) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSizes.p12,
                                    ),
                                    child: SellerOrderCard(
                                      record: record,
                                      onOpenDetails: () async {
                                        await context.push(
                                          AppRoutes.sellerOrderDetails,
                                          extra: record,
                                        );
                                        if (context.mounted) {
                                          cubit.loadPortalData();
                                        }
                                      },
                                      onAcceptTap: () =>
                                          cubit.updateOrderStatus(
                                            record.order.id,
                                            OrderStatus.processing,
                                          ),
                                      onRejectTap: () =>
                                          cubit.updateOrderStatus(
                                            record.order.id,
                                            OrderStatus.cancelled,
                                          ),
                                      onPackShipTap: () =>
                                          cubit.updateOrderStatus(
                                            record.order.id,
                                            OrderStatus.shipped,
                                          ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: SellerBottomNavBar(
              currentIndex: 1,
              pendingOrdersCount: state.metrics.pendingOrdersCount,
              onTap: (index) => navigateSellerTab(
                context,
                index,
                currentIndex: 1,
              ),
            ),
          );
        },
      ),
    );
  }
}
