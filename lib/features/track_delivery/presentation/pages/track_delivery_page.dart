import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/presentation/widgets/order_delivery_journey_animator.dart';
import '../widgets/track_order_details_card.dart';
import '../widgets/track_order_summary_card.dart';

class TrackDeliveryPage extends StatelessWidget {
  final OrderModel order;

  const TrackDeliveryPage({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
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
                // Minimal Sticky Top App Bar
                Container(
                  height: AppSizes.detailsAppBarHeight,
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p12),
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
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.orders);
                          }
                        },
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        AppStrings.trackDeliveryTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontBody,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSizes.iconActionButtonSize),
                    ],
                  ),
                ),

                // Clean & Simple Scrollable Tracking Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    children: [
                      // 1. Order Reference, Status & Estimated Delivery
                      TrackOrderSummaryCard(order: order),
                      const SizedBox(height: AppSizes.p16),

                      // 2. Animated Live Delivery Progress (Pending -> Packaged -> Shipped -> Delivered)
                      OrderDeliveryJourneyAnimator(status: order.status),
                      const SizedBox(height: AppSizes.p4),

                      // 3. Delivery Address Card
                      TrackDestinationCard(order: order),
                      const SizedBox(height: AppSizes.p16),

                      // 4. Ordered Items & Total Amount
                      TrackOrderDetailsCard(order: order),
                      const SizedBox(height: AppSizes.p20),

                      // 5. Simple Back to Home Button
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: OutlinedButton.icon(
                          onPressed: () => context.go(AppRoutes.home),
                          icon: const Icon(
                            Icons.storefront_outlined,
                            size: AppSizes.iconSmall,
                          ),
                          label: Text(
                            AppStrings.backToHomeButton,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSmall,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            side: BorderSide(color: colors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
