import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';

class ProductDetailsAppBar extends StatelessWidget {
  final bool isFavorite;
  final int cartCount;
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback onCartTap;

  const ProductDetailsAppBar({
    super.key,
    required this.isFavorite,
    required this.cartCount,
    required this.onBackTap,
    required this.onShareTap,
    required this.onFavoriteTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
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
          Row(
            children: [
              IconButton(
                onPressed: onBackTap,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: colors.textLabel,
                ),
              ),
              const SizedBox(width: AppSizes.p4),
              Text(
                AppStrings.productDetailsTitle,
                style: TextStyle(
                  fontSize: AppSizes.fontBody,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          Row(
            children: [
              _CircleIconAction(
                icon: Icons.share_outlined,
                color: colors.textBody,
                onTap: onShareTap,
              ),
              _CircleIconAction(
                icon: isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? AppColors.rose500 : colors.textHint,
                onTap: onFavoriteTap,
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _CircleIconAction(
                    icon: Icons.shopping_cart_outlined,
                    color: colors.textLabel,
                    onTap: onCartTap,
                  ),
                  if (cartCount > 0)
                    Positioned(
                      top: AppSizes.p2,
                      right: AppSizes.p2,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.notificationBadgeSize,
                          minHeight: AppSizes.notificationBadgeSize,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p2,
                        ),
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          cartCount.toString(),
                          style: const TextStyle(
                            fontSize: AppSizes.fontMicro,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleIconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleIconAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSizes.iconActionButtonSize,
          height: AppSizes.iconActionButtonSize,
          child: Icon(icon, size: AppSizes.iconSmall, color: color),
        ),
      ),
    );
  }
}
