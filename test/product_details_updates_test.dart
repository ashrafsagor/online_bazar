import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:online_bazar/core/constants/app_routes.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:online_bazar/core/theme/app_theme.dart';
import 'package:online_bazar/features/home/data/models/product_model.dart';
import 'package:online_bazar/features/orders/data/models/order_model.dart';
import 'package:online_bazar/features/orders/data/repositories/orders_repository.dart';
import 'package:online_bazar/features/product_details/presentation/pages/product_details_page.dart';
import 'package:online_bazar/features/product_details/presentation/pages/store_products_page.dart';
import 'package:online_bazar/l10n/app_localizations.dart';

void main() {
  setUp(() {
    OrdersRepository.clearSession();
    AppStrings.setLocale(const Locale('en'));
    AppTheme.setThemeMode(ThemeMode.light);
  });

  tearDown(() {
    OrdersRepository.clearSession();
  });

  testWidgets(
    'ProductDetailsPage hides authentic text, opens Store page, and unlocks review after delivery',
    (WidgetTester tester) async {
      final product = ProductModel.fallbackProducts[1]; // Organic Himsagar Mango

      final testRouter = GoRouter(
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => const Scaffold(body: Text('Home Stub')),
          ),
          GoRoute(
            path: AppRoutes.productDetails,
            builder: (_, state) => ProductDetailsPage(
              args: state.extra as ProductDetailsArgs,
            ),
          ),
          GoRoute(
            path: AppRoutes.store,
            builder: (_, state) => StoreProductsPage(
              args: state.extra as StoreProductsArgs,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: testRouter,
        ),
      );

      testRouter.push(
        AppRoutes.productDetails,
        extra: ProductDetailsArgs(product: product),
      );
      await tester.pumpAndSettle();

      // 1. Specifications card should NOT show 100% Authentic Guarantee text
      expect(find.text(AppStrings.authenticGuaranteeText), findsNothing);
      expect(find.text(AppStrings.warrantyBadgeText), findsNothing);

      // 2. Before buying/delivery, Write Review button is locked behind Verified Buyer Policy
      await tester.scrollUntilVisible(
        find.text(AppStrings.customerReviewsTitle),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.textContaining('Verified Buyer Policy'),
        findsOneWidget,
      );

      // 3. Visit Store navigates to StoreProductsPage instead of popping back
      await tester.scrollUntilVisible(
        find.text(AppStrings.visitStoreLabel),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(AppStrings.visitStoreLabel));
      await tester.pumpAndSettle();

      expect(find.text('Search inside ${product.shopName}...'), findsOneWidget);

      // Pop back to ProductDetailsPage, then simulate a Delivered order for this product
      testRouter.pop();
      await tester.pumpAndSettle();

      OrdersRepository.recordSessionOrder(
        OrderModel(
          id: 'ord-delivered-1',
          orderNumber: '#OB-9991',
          buyerId: 'local-buyer',
          subtotal: product.price,
          deliveryFee: 60,
          discount: 0,
          totalAmount: product.price + 60,
          paymentMethod: 'COD',
          paymentStatus: 'paid',
          status: OrderStatus.delivered,
          deliveryAddress: 'Dhanmondi, Dhaka',
          recipientPhone: '01700000000',
          notes: '',
          createdAt: DateTime.now(),
          items: [
            OrderItemModel(
              id: 'item-1',
              orderId: 'ord-delivered-1',
              productId: product.id,
              shopId: product.shopId,
              productTitle: product.title,
              productImage: product.imageUrl,
              unitPrice: product.price,
              quantity: 1,
              lineTotal: product.price,
            ),
          ],
        ),
      );

      // Re-open ProductDetailsPage so eligibility refreshes with Delivered order
      testRouter.pop();
      await tester.pumpAndSettle();
      testRouter.push(
        AppRoutes.productDetails,
        extra: ProductDetailsArgs(product: product),
      );
      await tester.pumpAndSettle();

      final writeBtn = find.text('Write a Verified Review');
      await tester.scrollUntilVisible(
        writeBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(writeBtn);
      await tester.pumpAndSettle();
      expect(writeBtn, findsOneWidget);

      await tester.tap(writeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Rate & Review Product'), findsOneWidget);
      await tester.tap(find.text('Authentic Quality'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Verified Review'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Authentic Quality.'), findsOneWidget);
    },
  );
}
