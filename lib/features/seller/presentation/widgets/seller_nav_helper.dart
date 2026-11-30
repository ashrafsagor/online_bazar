import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';

void navigateSellerTab(BuildContext context, int index, {int currentIndex = -1}) {
  if (index == currentIndex) return;
  switch (index) {
    case 0:
      context.go(AppRoutes.sellerDashboard);
      break;
    case 1:
      context.go(AppRoutes.sellerOrders);
      break;
    case 2:
      context.go(AppRoutes.sellerProducts);
      break;
    case 3:
      context.go(AppRoutes.sellerShop);
      break;
  }
}
