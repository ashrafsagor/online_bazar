import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';

class _PatternIconData {
  final IconData icon;
  final double size;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;

  const _PatternIconData({
    required this.icon,
    this.size = AppSizes.iconLarge,
    this.top,
    this.bottom,
    this.left,
    this.right,
  });
}

/// Decorative background icon pattern for the Splash Screen.
class SplashBackgroundPattern extends StatelessWidget {
  const SplashBackgroundPattern({super.key});

  static const List<_PatternIconData> _items = [
    _PatternIconData(icon: Icons.headset, top: 100, left: 40),
    _PatternIconData(
      icon: Icons.shopping_cart,
      size: AppSizes.iconMedium,
      top: 150,
      right: 60,
    ),
    _PatternIconData(
      icon: Icons.phone_android,
      size: AppSizes.iconMedium,
      top: 250,
      left: 80,
    ),
    _PatternIconData(icon: Icons.watch, top: 300, right: 80),
    _PatternIconData(icon: Icons.inventory_2, top: 450, left: 30),
    _PatternIconData(icon: Icons.checkroom, top: 480, right: 40),
    _PatternIconData(
      icon: Icons.apple,
      size: AppSizes.iconMedium,
      bottom: 250,
      left: 50,
    ),
    _PatternIconData(
      icon: Icons.local_shipping,
      size: AppSizes.iconMedium,
      bottom: 200,
      right: 70,
    ),
    _PatternIconData(icon: Icons.storefront, bottom: 100, left: 70),
    _PatternIconData(icon: Icons.shopping_bag, bottom: 80, right: 50),
  ];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.05,
        child: Stack(
          fit: StackFit.expand,
          children: _items
              .map(
                (item) => Positioned(
                  top: item.top,
                  bottom: item.bottom,
                  left: item.left,
                  right: item.right,
                  child: Icon(
                    item.icon,
                    size: item.size,
                    color: AppColors.white,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
