import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/modern_bottom_nav_dock.dart';

class SellerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final int pendingOrdersCount;
  final ValueChanged<int> onTap;

  const SellerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.pendingOrdersCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    AppStrings.of(context);

    return ModernBottomNavDock(
      dockId: 'seller_nav_dock',
      activeSlot: currentIndex.clamp(0, 3),
      items: [
        ModernNavBarItemData(
          icon: Icons.space_dashboard_outlined,
          activeIcon: Icons.space_dashboard_rounded,
          label: AppStrings.sellerNavDashboard,
          onTap: () => onTap(0),
        ),
        ModernNavBarItemData(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          label: AppStrings.sellerNavOrders,
          badgeCount: pendingOrdersCount,
          onTap: () => onTap(1),
        ),
        ModernNavBarItemData(
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2_rounded,
          label: AppStrings.sellerNavProducts,
          onTap: () => onTap(2),
        ),
        ModernNavBarItemData(
          icon: Icons.storefront_outlined,
          activeIcon: Icons.storefront_rounded,
          label: AppStrings.sellerNavShop,
          onTap: () => onTap(3),
        ),
      ],
    );
  }
}
