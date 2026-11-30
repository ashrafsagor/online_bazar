import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class OrderFailedPage extends StatelessWidget {
  final String? reason;

  const OrderFailedPage({
    super.key,
    this.reason,
  });

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;
    final subtitle = (reason != null && reason!.trim().isNotEmpty)
        ? reason!
        : AppStrings.orderFailedSubtitle;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.mobileShellMaxWidth,
            ),
            child: Column(
              children: [
                // Stitch Header: Back + Order Status + Home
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
                            context.go(AppRoutes.cart);
                          }
                        },
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        AppStrings.orderStatusHeaderTitle,
                        style: TextStyle(
                          fontSize: AppSizes.fontBody,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: Icon(
                          Icons.home_outlined,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Centered Failure Notice
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: AppSizes.logoContainerSize - AppSizes.p16,
                            height: AppSizes.logoContainerSize - AppSizes.p16,
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: AppSizes.authLogoBoxSize,
                              height: AppSizes.authLogoBoxSize,
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.error.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: AppSizes.p16,
                                    offset: const Offset(0, AppSizes.p4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: AppSizes.iconLarge - AppSizes.p6,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.p20),
                          Text(
                            AppStrings.orderFailedTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppSizes.fontTitle,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSizes.p10),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppSizes.fontSmall,
                              color: colors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Pinned Actions: Retry Payment / Back to Cart
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.p24,
                    AppSizes.p12,
                    AppSizes.p24,
                    AppSizes.p24,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.cart);
                            }
                          },
                          icon: const Icon(
                            Icons.refresh_rounded,
                            size: AppSizes.iconXS,
                          ),
                          label: Text(
                            AppStrings.retryPaymentButton,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSmall,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p12),
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: OutlinedButton(
                          onPressed: () => context.go(AppRoutes.cart),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: colors.card,
                            foregroundColor: colors.textLabel,
                            side: BorderSide(
                              color: colors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radius12,
                              ),
                            ),
                          ),
                          child: Text(
                            AppStrings.backToCartButton,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSmall,
                              fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }
}
