import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../orders/data/models/order_model.dart';
import '../../data/repositories/seller_repository.dart';
import '../cubit/seller_portal_cubit.dart';
import '../cubit/seller_portal_state.dart';
import '../widgets/seller_bottom_nav_bar.dart';
import '../widgets/seller_nav_helper.dart';
import '../widgets/seller_order_card.dart';

class SellerDashboardPage extends StatelessWidget {
  const SellerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);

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
          final colors = context.colors;
          final metrics = state.metrics;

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
                      // Sticky Top Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p16,
                          vertical: AppSizes.p12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(
                            bottom: BorderSide(color: colors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: AppSizes.detailsShopAvatarSize,
                              height: AppSizes.detailsShopAvatarSize,
                              decoration: BoxDecoration(
                                color: colors.primarySoftBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.primarySoftBorder,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.center,
                              child: SellerRepository.sessionLogoBytes != null
                                  ? Image.memory(
                                      SellerRepository.sessionLogoBytes!,
                                      width: AppSizes.detailsShopAvatarSize,
                                      height: AppSizes.detailsShopAvatarSize,
                                      fit: BoxFit.cover,
                                    )
                                  : (state.shop.logoUrl.isNotEmpty
                                        ? Image.network(
                                            state.shop.logoUrl,
                                            width:
                                                AppSizes.detailsShopAvatarSize,
                                            height:
                                                AppSizes.detailsShopAvatarSize,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Text(
                                              state.shop.initials,
                                              style: TextStyle(
                                                fontSize: AppSizes.fontSmall,
                                                fontWeight: FontWeight.w800,
                                                color: colors.primaryText,
                                              ),
                                            ),
                                          )
                                        : Text(
                                            state.shop.initials,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontSmall,
                                              fontWeight: FontWeight.w800,
                                              color: colors.primaryText,
                                            ),
                                          )),
                            ),
                            const SizedBox(width: AppSizes.p10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          state.shop.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontBody,
                                            fontWeight: FontWeight.w800,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (state.shop.isVerified) ...[
                                        const SizedBox(width: AppSizes.p4),
                                        const Icon(
                                          Icons.verified_rounded,
                                          size: AppSizes.p16,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    '${AppStrings.sellerPortalSubtitle} • ${state.shop.vendorCode}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontXXS,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.p10,
                                vertical: AppSizes.p4,
                              ),
                              decoration: BoxDecoration(
                                color: state.shop.isOpen
                                    ? colors.primarySoftBg
                                    : colors.amberSoftBg,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                                border: Border.all(
                                  color: state.shop.isOpen
                                      ? colors.primarySoftBorder
                                      : AppColors.secondary.withValues(
                                          alpha: 0.35,
                                        ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: AppSizes.stockDotSize,
                                    height: AppSizes.stockDotSize,
                                    decoration: BoxDecoration(
                                      color: state.shop.isOpen
                                          ? AppColors.primary
                                          : AppColors.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.p4),
                                  Text(
                                    state.statusLabel,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontMicro,
                                      fontWeight: FontWeight.w700,
                                      color: state.shop.isOpen
                                          ? colors.primaryText
                                          : colors.amberText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSizes.p6),
                            IconButton(
                              onPressed: () =>
                                  context.go(AppRoutes.sellerOrders),
                              icon: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    color: colors.textBody,
                                  ),
                                  if (metrics.pendingOrdersCount > 0)
                                    Positioned(
                                      top: -2,
                                      right: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: AppColors.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          metrics.pendingOrdersCount.toString(),
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.white,
                                            height: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main Dashboard Body
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: cubit.loadPortalData,
                          child: ListView(
                            padding: const EdgeInsets.all(AppSizes.p16),
                            children: [
                              // Emerald Revenue Hero Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSizes.p20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primaryDark,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radius16,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.22,
                                      ),
                                      blurRadius: AppSizes.p16,
                                      offset: const Offset(0, AppSizes.p6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            AppStrings.totalShopBalanceLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: AppSizes.fontCaption,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.white.withValues(
                                                alpha: 0.9,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSizes.p8),
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSizes.p10,
                                              vertical: AppSizes.p4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.white.withValues(
                                                alpha: 0.16,
                                              ),
                                              borderRadius: BorderRadius.circular(
                                                AppSizes.radiusFull,
                                              ),
                                            ),
                                            child: Text(
                                              '${AppStrings.thisMonthLabel}: ${metrics.formattedMonthRevenue}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: AppSizes.fontMicro,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSizes.p8),
                                    Wrap(
                                      spacing: AppSizes.p10,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          metrics.formattedBalance,
                                          style: const TextStyle(
                                            fontSize: AppSizes.fontHeadline,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.white,
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSizes.p8,
                                            vertical: AppSizes.p4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.white.withValues(
                                              alpha: 0.16,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.radiusFull,
                                            ),
                                          ),
                                          child: const Text(
                                            '↑ +18.4%',
                                            style: TextStyle(
                                              fontSize: AppSizes.fontMicro,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSizes.p16),
                                    Container(
                                      padding: const EdgeInsets.only(
                                        top: AppSizes.p12,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          top: BorderSide(
                                            color: AppColors.white.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Wrap(
                                              spacing: AppSizes.p16,
                                              runSpacing: AppSizes.p6,
                                              children: [
                                                _HeroSubMetric(
                                                  label:
                                                      AppStrings.todaySalesLabel,
                                                  value: metrics
                                                      .formattedTodaySales,
                                                ),
                                                _HeroSubMetric(
                                                  label: AppStrings
                                                      .pendingPayoutLabel,
                                                  value: metrics
                                                      .formattedPendingPayout,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: AppSizes.p8),
                                          ElevatedButton(
                                            onPressed: metrics.balance > 0
                                                ? cubit.withdrawBalance
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.white,
                                              foregroundColor:
                                                  AppColors.primaryDark,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: AppSizes.p14,
                                                    vertical: AppSizes.p8,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppSizes.radiusFull,
                                                    ),
                                              ),
                                            ),
                                            child: Text(
                                              AppStrings.withdrawButton,
                                              style: const TextStyle(
                                                fontSize: AppSizes.fontXXS,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSizes.p16),

                              // 2x2 KPI Stats Grid
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisSpacing: AppSizes.p12,
                                mainAxisSpacing: AppSizes.p12,
                                childAspectRatio: 1.48,
                                children: [
                                  _KpiTile(
                                    icon: Icons.pending_actions_rounded,
                                    iconBg: colors.amberSoftBg,
                                    iconColor: colors.amberText,
                                    label: AppStrings.sellerPendingOrdersKpi,
                                    value:
                                        metrics.pendingOrdersCount.toString(),
                                    subtext: AppStrings.needsActionLabel,
                                    onTap: () =>
                                        context.go(AppRoutes.sellerOrders),
                                  ),
                                  _KpiTile(
                                    icon: Icons.inventory_2_outlined,
                                    iconBg: colors.skySoftBg,
                                    iconColor: colors.skyText,
                                    label: AppStrings.sellerActiveProductsKpi,
                                    value:
                                        metrics.activeProductsCount.toString(),
                                    subtext: AppStrings.myProductsTitle,
                                    onTap: () =>
                                        context.go(AppRoutes.sellerProducts),
                                  ),
                                  _KpiTile(
                                    icon: Icons.warning_amber_rounded,
                                    iconBg: colors.roseSoftBg,
                                    iconColor: AppColors.error,
                                    label: AppStrings.sellerLowStockKpi,
                                    value: metrics.lowStockCount.toString(),
                                    subtext: AppStrings.belowThresholdLabel,
                                    onTap: () =>
                                        context.go(AppRoutes.sellerProducts),
                                  ),
                                  _KpiTile(
                                    icon: Icons.check_circle_outline_rounded,
                                    iconBg: colors.primarySoftBg,
                                    iconColor: colors.primaryText,
                                    label: AppStrings.sellerCompletedKpi,
                                    value: metrics.completedOrdersCount
                                        .toString(),
                                    subtext: AppStrings.fulfillmentRateLabel,
                                    onTap: () =>
                                        context.go(AppRoutes.sellerOrders),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.p16),

                              // Quick Actions Row (Orders & Shop Profile)
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickActionChip(
                                      icon: Icons.receipt_long_outlined,
                                      label: AppStrings.viewOrdersQuickAction,
                                      bgColor: colors.amberSoftBg,
                                      fgColor: colors.amberText,
                                      onTap: () =>
                                          context.go(AppRoutes.sellerOrders),
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.p8),
                                  Expanded(
                                    child: _QuickActionChip(
                                      icon: Icons.storefront_outlined,
                                      label: AppStrings.shopProfileQuickAction,
                                      bgColor: colors.skySoftBg,
                                      fgColor: colors.skyText,
                                      onTap: () =>
                                          context.go(AppRoutes.sellerShop),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.p20),

                              // Recent Incoming Orders Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      AppStrings.recentIncomingOrdersTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontBody,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.p8),
                                  TextButton(
                                    onPressed: () =>
                                        context.go(AppRoutes.sellerOrders),
                                    child: Text(
                                      AppStrings.viewAllLabel,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontCaption,
                                        fontWeight: FontWeight.w700,
                                        color: colors.primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.p8),

                              // Recent Incoming Orders List
                              ...state.orders.take(3).map(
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
              currentIndex: 0,
              pendingOrdersCount: metrics.pendingOrdersCount,
              onTap: (index) => navigateSellerTab(
                context,
                index,
                currentIndex: 0,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeroSubMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroSubMetric({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            color: AppColors.white.withValues(alpha: 0.78),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final String subtext;
  final VoidCallback onTap;

  const _KpiTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtext,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(AppSizes.radius16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius16),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radius16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: AppSizes.qtyControlButtonSize,
                    height: AppSizes.qtyControlButtonSize,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppSizes.radius8),
                    ),
                    child: Icon(
                      icon,
                      size: AppSizes.iconXS,
                      color: iconColor,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: AppSizes.fontTitle - 2,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontCaption,
                      fontWeight: FontWeight.w700,
                      color: colors.textHeading,
                    ),
                  ),
                  Text(
                    subtext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSizes.radius12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p8,
            vertical: AppSizes.p12,
          ),
          child: Column(
            children: [
              Icon(icon, size: AppSizes.iconSmall, color: fgColor),
              const SizedBox(height: AppSizes.p4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppSizes.fontXXS,
                  fontWeight: FontWeight.w800,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
