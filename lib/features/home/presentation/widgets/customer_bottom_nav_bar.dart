import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/modern_bottom_nav_dock.dart';

class CustomerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final int cartBadgeCount;
  final ValueChanged<int> onTap;

  const CustomerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.cartBadgeCount,
    required this.onTap,
  });

  int get _activeSlot {
    if (currentIndex == 1 || currentIndex == 2) return 1;
    if (currentIndex == 3) return 2;
    if (currentIndex >= 4) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);

    return ModernBottomNavDock(
      dockId: 'customer_nav_dock',
      activeSlot: _activeSlot,
      items: [
        ModernNavBarItemData(
          label: AppStrings.navHome,
          icon: Icons.storefront_outlined,
          activeIcon: Icons.storefront_rounded,
          onTap: () => onTap(0),
        ),
        ModernNavBarItemData(
          label: AppStrings.navCart,
          icon: Icons.shopping_bag_outlined,
          activeIcon: Icons.shopping_bag_rounded,
          badgeCount: cartBadgeCount,
          onTap: () => onTap(1),
        ),
        ModernNavBarItemData(
          label: AppStrings.navOrders,
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          showLiveDot: true,
          onTap: () => onTap(3),
        ),
        ModernNavBarItemData(
          label: AppStrings.navAccount,
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          onTap: () => onTap(4),
        ),
      ],
    );
  }
}
