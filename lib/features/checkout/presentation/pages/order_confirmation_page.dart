import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../data/models/checkout_models.dart';

class OrderConfirmationPage extends StatelessWidget {
  final OrderConfirmationModel confirmation;

  const OrderConfirmationPage({
    super.key,
    required this.confirmation,
  });

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);
    final colors = context.colors;
    final phoneText =
        confirmation.order?.recipientPhone.isNotEmpty == true
            ? confirmation.order!.recipientPhone
            : AppConstants.defaultCustomerPhone;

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
                // Minimal Focused Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p16,
                    vertical: AppSizes.p12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        AppStrings.orderConfirmationTitle,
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
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Centered Celebration Status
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
                              color: AppColors.primary.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: AppSizes.authLogoBoxSize,
                              height: AppSizes.authLogoBoxSize,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: AppSizes.p16,
                                    offset: const Offset(0, AppSizes.p4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                size: AppSizes.iconLarge - AppSizes.p6,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.p20),
                          Text(
                            AppStrings.orderPlacedSuccessTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppSizes.fontTitle,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSizes.p8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.p12,
                              vertical: AppSizes.p6,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primarySoftBg,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusFull,
                              ),
                              border: Border.all(
                                color: colors.primarySoftBorder,
                              ),
                            ),
                            child: Text(
                              '${confirmation.orderNumber} • ${confirmation.formattedTotal} (${confirmation.paymentMethod})',
                              style: TextStyle(
                                fontSize: AppSizes.fontCaption,
                                fontWeight: FontWeight.w700,
                                color: colors.primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.p12),
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: AppSizes.fontSmall,
                                color: colors.textSecondary,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: '${AppStrings.confirmationSmsPrefix} ',
                                ),
                                TextSpan(
                                  text: phoneText,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textLabel,
                                  ),
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Pinned Bottom Actions
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.p16,
                    AppSizes.p8,
                    AppSizes.p16,
                    AppSizes.p24,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: ElevatedButton(
                          onPressed: () {
                            if (confirmation.order != null) {
                              context.go(
                                AppRoutes.trackDelivery,
                                extra: confirmation.order,
                              );
                            } else {
                              context.go(AppRoutes.orders);
                            }
                          },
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.trackDeliveryButton,
                                style: const TextStyle(
                                  fontSize: AppSizes.fontSmall,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: AppSizes.p8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: AppSizes.iconXS,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p10),
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: OutlinedButton(
                          onPressed: () => context.go(AppRoutes.home),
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
                            AppStrings.continueShoppingButton,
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
