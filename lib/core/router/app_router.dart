import 'package:go_router/go_router.dart';

import '../../features/account/presentation/pages/account_page.dart';
import '../../features/auth/presentation/pages/blocked_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/checkout/data/models/checkout_models.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/order_confirmation_page.dart';
import '../../features/checkout/presentation/pages/order_failed_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/home/data/models/product_model.dart';
import '../../features/home/data/repositories/home_repository.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/orders/data/models/order_model.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/product_details/presentation/pages/product_details_page.dart';
import '../../features/product_details/presentation/pages/store_products_page.dart';
import '../../features/seller/data/models/seller_models.dart';
import '../../features/seller/presentation/pages/seller_dashboard_page.dart';
import '../../features/seller/presentation/pages/seller_order_details_page.dart';
import '../../features/seller/presentation/pages/seller_orders_page.dart';
import '../../features/seller/presentation/pages/seller_product_form_page.dart';
import '../../features/seller/presentation/pages/seller_products_page.dart';
import '../../features/seller/presentation/pages/seller_shop_profile_page.dart';
import '../../features/seller/presentation/pages/seller_shop_setup_page.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/track_delivery/presentation/pages/track_delivery_page.dart';
import '../constants/app_routes.dart';

/// Centralized declarative router configuration using `go_router`.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        name: AppRoutes.signUpName,
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.blocked,
        name: AppRoutes.blockedName,
        builder: (context, state) {
          final reason = state.extra is String ? state.extra as String : null;
          return BlockedAccountPage(reason: reason);
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.categories,
        name: AppRoutes.categoriesName,
        builder: (context, state) {
          final initialCategory = state.extra is String
              ? state.extra as String
              : null;
          return CategoriesPage(initialCategory: initialCategory);
        },
      ),
      GoRoute(
        path: AppRoutes.productDetails,
        name: AppRoutes.productDetailsName,
        builder: (context, state) {
          final extra = state.extra;
          final args = extra is ProductDetailsArgs
              ? extra
              : ProductDetailsArgs(
                  product: ProductModel.fallbackProducts.first,
                );
          return ProductDetailsPage(args: args);
        },
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final product =
              HomeRepository.cachedProductsById[id] ??
              ProductModel.fallbackProducts.first;
          return ProductDetailsPage(args: ProductDetailsArgs(product: product));
        },
      ),
      GoRoute(
        path: AppRoutes.store,
        name: AppRoutes.storeName,
        builder: (context, state) {
          final extra = state.extra;
          final args = extra is StoreProductsArgs
              ? extra
              : StoreProductsArgs(
                  shopId: ProductModel.fallbackProducts.first.shopId,
                  shopName: ProductModel.fallbackProducts.first.shopName,
                );
          return StoreProductsPage(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        name: AppRoutes.cartName,
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        name: AppRoutes.checkoutName,
        builder: (context, state) {
          final extra = state.extra;
          final args = extra is CheckoutArgs
              ? extra
              : CheckoutArgs(
                  items: [
                    CheckoutItem(
                      product: ProductModel.fallbackProducts.first,
                      quantity: 1,
                    ),
                  ],
                );
          return CheckoutPage(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: AppRoutes.favoritesName,
        builder: (context, state) => const FavoritesPage(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        name: AppRoutes.ordersName,
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: AppRoutes.trackDelivery,
        name: AppRoutes.trackDeliveryName,
        builder: (context, state) {
          final extra = state.extra;
          final order = extra is OrderModel
              ? extra
              : OrderModel.fallbackOrders.first;
          return TrackDeliveryPage(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.orderConfirmation,
        name: AppRoutes.orderConfirmationName,
        builder: (context, state) {
          final extra = state.extra;
          final confirmation = extra is OrderConfirmationModel
              ? extra
              : OrderConfirmationModel(
                  orderNumber: OrderModel.fallbackOrders.first.orderNumber,
                  totalAmount: OrderModel.fallbackOrders.first.totalAmount,
                  paymentMethod: OrderModel.fallbackOrders.first.paymentMethod,
                  itemCount: OrderModel.fallbackOrders.first.totalItemCount,
                  order: OrderModel.fallbackOrders.first,
                );
          return OrderConfirmationPage(confirmation: confirmation);
        },
      ),
      GoRoute(
        path: AppRoutes.orderFailed,
        name: AppRoutes.orderFailedName,
        builder: (context, state) {
          final reason = state.extra is String ? state.extra as String : null;
          return OrderFailedPage(reason: reason);
        },
      ),
      GoRoute(
        path: AppRoutes.account,
        name: AppRoutes.accountName,
        builder: (context, state) => const AccountPage(),
      ),
      GoRoute(
        path: AppRoutes.sellerOnboarding,
        name: AppRoutes.sellerOnboardingName,
        builder: (context, state) => const SellerShopSetupPage(),
      ),
      GoRoute(
        path: AppRoutes.sellerDashboard,
        name: AppRoutes.sellerDashboardName,
        builder: (context, state) => const SellerDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.sellerOrders,
        name: AppRoutes.sellerOrdersName,
        builder: (context, state) => const SellerOrdersPage(),
      ),
      GoRoute(
        path: AppRoutes.sellerOrderDetails,
        name: AppRoutes.sellerOrderDetailsName,
        builder: (context, state) {
          final extra = state.extra;
          final record = extra is SellerOrderRecord
              ? extra
              : SellerOrderRecord(
                  customerName: 'Rahim Ahmed',
                  order: OrderModel.fallbackOrders.first,
                );
          return SellerOrderDetailsPage(record: record);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerProducts,
        name: AppRoutes.sellerProductsName,
        builder: (context, state) => const SellerProductsPage(),
      ),
      GoRoute(
        path: AppRoutes.sellerProductForm,
        name: AppRoutes.sellerProductFormName,
        builder: (context, state) {
          final extra = state.extra;
          final item = extra is SellerProductItem ? extra : null;
          return SellerProductFormPage(existingItem: item);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerShop,
        name: AppRoutes.sellerShopName,
        builder: (context, state) => const SellerShopProfilePage(),
      ),
    ],
  );
}
