import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class HomeSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onFilterTap;
  final String? hintText;

  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.onFilterTap,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedHint = hintText ?? AppStrings.searchProductsHint;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: AppSizes.filterButtonSize,
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSizes.radius16),
              border: Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: AppSizes.p6,
                  offset: const Offset(0, AppSizes.p2),
                ),
              ],
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w500,
                color: colors.textHeading,
              ),
              decoration: InputDecoration(
                hintText: resolvedHint,
                hintStyle: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  fontWeight: FontWeight.w500,
                  color: colors.textHint,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.textHint,
                  size: AppSizes.iconSmall,
                ),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        onPressed: onClear,
                        icon: Icon(
                          Icons.close_rounded,
                          size: AppSizes.iconXS,
                          color: colors.textHint,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius16),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p12,
                ),
              ),
            ),
          ),
        ),
        if (onFilterTap != null) ...[
          const SizedBox(width: AppSizes.p10),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSizes.radius16),
            elevation: 0,
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(AppSizes.radius16),
              child: Container(
                width: AppSizes.filterButtonSize,
                height: AppSizes.filterButtonSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSizes.radius16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: AppSizes.p10,
                      offset: const Offset(0, AppSizes.p4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.white,
                  size: AppSizes.iconSmall,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
