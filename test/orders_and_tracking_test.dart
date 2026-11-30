import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_bazar/core/constants/app_constants.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:online_bazar/features/home/data/models/product_model.dart';
import 'package:online_bazar/features/orders/data/models/order_model.dart';
import 'package:online_bazar/features/orders/data/repositories/orders_repository.dart';
import 'package:online_bazar/features/orders/presentation/pages/orders_page.dart';
import 'package:online_bazar/features/track_delivery/presentation/pages/track_delivery_page.dart';
import 'package:online_bazar/l10n/app_localizations.dart';

void main() {
  testWidgets('OrdersPage renders orders and switches status filter tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OrdersPage(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(AppStrings.myOrdersTitle), findsOneWidget);
    // 1st tab is Pending -> shows pending order #ORD-9104
    expect(find.text('#ORD-9104'), findsOneWidget);

    // Tap on order card to expand animated delivery journey
    await tester.tap(find.text('#ORD-9104'));
    await tester.pumpAndSettle();
    expect(find.text('Packaged'), findsOneWidget);

    // Filter to Shipped orders
    await tester.tap(find.text('${AppStrings.orderStatusShipped} (1)'));
    await tester.pumpAndSettle();
    expect(find.text('#ORD-8492'), findsOneWidget);

    // Filter to Delivered orders only
    final deliveredTab = find.text('${AppStrings.orderFilterDelivered} (1)');
    await tester.ensureVisible(deliveredTab);
    await tester.pumpAndSettle();
    await tester.tap(deliveredTab);
    await tester.pumpAndSettle();

    expect(find.text('#ORD-8492'), findsNothing);
    expect(find.text('#ORD-7315'), findsOneWidget);

    // Filter to Cancelled orders -> empty state
    final cancelledTab = find.text('${AppStrings.orderFilterCancelled} (0)');
    await tester.ensureVisible(cancelledTab);
    await tester.tap(cancelledTab);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emptyOrdersTitle), findsOneWidget);
  });

  testWidgets(
    'TrackDeliveryPage renders simplified tracking animation, address, and order details',
    (WidgetTester tester) async {
      final sampleOrder = OrderModel.fallbackOrders.firstWhere(
        (o) => o.status == OrderStatus.shipped,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TrackDeliveryPage(order: sampleOrder),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(AppStrings.trackDeliveryTitle), findsOneWidget);
      expect(find.text(sampleOrder.orderNumber), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Packaged'), findsOneWidget);
      expect(find.text('Shipped'), findsWidgets);
      expect(find.text('Delivered'), findsOneWidget);
      expect(find.text(AppStrings.deliveryAddressTitle), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text(AppStrings.orderDetailsTitle),
        150.0,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(AppStrings.orderDetailsTitle), findsOneWidget);
    },
  );

  testWidgets('OrdersPage cancels pending order and updates Cancelled tab', (
    tester,
  ) async {
    addTearDown(OrdersRepository.clearSession);

    final sampleProduct = ProductModel.fallbackProducts.first;
    OrdersRepository.recordSessionOrder(
      OrderModel(
        id: 'pending-test-order-1',
        orderNumber: '#ORD-9001',
        buyerId: 'guest-user',
        subtotal: sampleProduct.price,
        deliveryFee: 60,
        discount: 0,
        totalAmount: sampleProduct.price + 60,
        paymentMethod: AppConstants.paymentMethodCod,
        paymentStatus: 'pending',
        status: OrderStatus.pending,
        deliveryAddress: AppConstants.defaultDeliveryAddress,
        recipientPhone: AppConstants.defaultCustomerPhone,
        notes: '',
        createdAt: DateTime.now(),
        items: [
          OrderItemModel(
            id: 'pending-item-1',
            orderId: 'pending-test-order-1',
            productId: sampleProduct.id,
            shopId: sampleProduct.shopId,
            productTitle: sampleProduct.title,
            productImage: sampleProduct.imageUrl,
            unitPrice: sampleProduct.price,
            quantity: 1,
            lineTotal: sampleProduct.price,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OrdersPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#ORD-9001'), findsOneWidget);
    expect(find.text('${AppStrings.orderFilterCancelled} (0)'), findsOneWidget);

    await tester.tap(find.text(AppStrings.cancelOrderButton).first);
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ElevatedButton, AppStrings.cancelOrderButton),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.orderCancelledSuccess), findsOneWidget);
    final cancelledTab = find.text('${AppStrings.orderFilterCancelled} (1)');
    expect(cancelledTab, findsOneWidget);

    await tester.ensureVisible(cancelledTab);
    await tester.pumpAndSettle();
    await tester.tap(cancelledTab);
    await tester.pumpAndSettle();

    expect(find.text('#ORD-9001'), findsOneWidget);
    expect(find.text(AppStrings.orderStatusCancelled), findsWidgets);
  });
}
