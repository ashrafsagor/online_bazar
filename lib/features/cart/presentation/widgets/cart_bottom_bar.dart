import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class CartBottomBar extends StatelessWidget {
  final String formattedTotal;
  final int selectedCount;
  final bool enabled;
  final VoidCallback onProceedTap;

  const CartBottomBar({
    super.key,
    required this.formattedTotal,
    required this.selectedCount,
    required this.enabled,
    required this.onProceedTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: AppSizes.p16,
            offset: const Offset(0, -AppSizes.p4),
          ),
        ],
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.mobileShellMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p16,
              vertical: AppSizes.p12,
            ),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.totalAmountLabel,
                      style: TextStyle(
                        fontSize: AppSizes.fontXXS,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      formattedTotal,
                      style: TextStyle(
                        fontSize: AppSizes.fontTitle - 2,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      AppStrings.inclusiveOfDelivery,
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w500,
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSizes.p16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: enabled ? onProceedTap : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.p14,
                        horizontal: AppSizes.p16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radius12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            selectedCount > 0
                                ? '${AppStrings.proceedToCheckoutButton} ($selectedCount)'
                                : AppStrings.proceedToCheckoutButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: AppSizes.fontCaption,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: AppSizes.p16,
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
    );
  }
}
