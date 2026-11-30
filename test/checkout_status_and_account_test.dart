import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:online_bazar/core/theme/app_colors.dart';
import 'package:online_bazar/core/theme/app_theme.dart';
import 'package:online_bazar/features/account/presentation/widgets/account_preferences_card.dart';
import 'package:online_bazar/l10n/app_localizations.dart';
import 'package:online_bazar/features/account/presentation/pages/account_page.dart';
import 'package:online_bazar/features/cart/presentation/pages/cart_page.dart';
import 'package:online_bazar/features/cart/presentation/widgets/cart_bottom_bar.dart';
import 'package:online_bazar/features/checkout/data/models/checkout_models.dart';
import 'package:online_bazar/features/checkout/presentation/pages/checkout_page.dart';
import 'package:online_bazar/features/checkout/presentation/pages/order_confirmation_page.dart';
import 'package:online_bazar/features/checkout/presentation/pages/order_failed_page.dart';
import 'package:online_bazar/features/home/data/models/product_model.dart';
import 'package:online_bazar/features/home/data/repositories/home_repository.dart';
import 'package:online_bazar/features/home/presentation/widgets/customer_bottom_nav_bar.dart';
import 'package:online_bazar/features/orders/data/models/order_model.dart';

void main() {
  testWidgets('OrderConfirmationPage renders Stitch success UI and actions', (
    WidgetTester tester,
  ) async {
    final sampleOrder = OrderModel.fallbackOrders.first;
    final confirmation = OrderConfirmationModel(
      orderNumber: sampleOrder.orderNumber,
      totalAmount: sampleOrder.totalAmount,
      paymentMethod: 'COD',
      itemCount: sampleOrder.totalItemCount,
      order: sampleOrder,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: OrderConfirmationPage(confirmation: confirmation),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(AppStrings.orderPlacedSuccessTitle), findsOneWidget);
    expect(find.text(AppStrings.trackDeliveryButton), findsOneWidget);
    expect(find.text(AppStrings.continueShoppingButton), findsOneWidget);
  });

  testWidgets('OrderFailedPage renders Stitch failure UI and retry actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: OrderFailedPage(
          reason: AppStrings.gatewayNotIntegratedMessage,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(AppStrings.orderFailedTitle), findsOneWidget);
    expect(find.text(AppStrings.gatewayNotIntegratedMessage), findsOneWidget);
    expect(find.text(AppStrings.retryPaymentButton), findsOneWidget);
    expect(find.text(AppStrings.backToCartButton), findsOneWidget);
  });

  testWidgets(
    'AccountPage renders settings, opens Switch Account modal, and handles Delete placeholder',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AccountPage(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Ashraf Sagor'), findsOneWidget);
      expect(find.text(AppStrings.appPreferencesTitle), findsOneWidget);

      // Open Switch Account modal
      await tester.tap(find.text('Ashraf Sagor'));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.switchAccountTitle), findsOneWidget);
      expect(find.text('Tanvir Ahmed'), findsOneWidget);

      // Switch to Tanvir Ahmed
      await tester.tap(find.text('Tanvir Ahmed'));
      await tester.pumpAndSettle();

      expect(find.text('Tanvir Ahmed'), findsOneWidget);

      // Scroll down to Delete Account button and verify placeholder message
      final deleteButton = find.text(AppStrings.deleteAccountButton);
      await tester.scrollUntilVisible(
        deleteButton,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
          '${AppStrings.deleteAccountButton} ${AppStrings.featureComingSoonSuffix}',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('CartPage keeps CustomerBottomNavBar visible with and without items', (
    WidgetTester tester,
  ) async {
    addTearDown(() {
      HomeRepository.sessionCartQuantities.clear();
      HomeRepository.cachedProductsById.clear();
    });

    // 1. Empty cart still displays bottom navigation bar
    HomeRepository.sessionCartQuantities.clear();
    await tester.pumpWidget(
      const MaterialApp(home: CartPage(key: ValueKey('empty-cart'))),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CustomerBottomNavBar), findsOneWidget);
    expect(find.byType(CartBottomBar), findsNothing);

    // 2. Populated cart displays both CartBottomBar and CustomerBottomNavBar
    final sampleProduct = ProductModel.fallbackProducts.first;
    HomeRepository.cachedProductsById[sampleProduct.id] = sampleProduct;
    HomeRepository.sessionCartQuantities[sampleProduct.id] = 2;

    await tester.pumpWidget(
      const MaterialApp(home: CartPage(key: ValueKey('populated-cart'))),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CartBottomBar), findsOneWidget);
    expect(find.byType(CustomerBottomNavBar), findsOneWidget);
  });

  testWidgets(
    'AccountPage separates Profile Edit (name/phone) from Delivery Address Edit',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AccountPage(key: ValueKey('edit-split'))),
      );
      await tester.pumpAndSettle();

      // 1. Pencil icon opens Edit Profile dialog with ONLY Name & Phone
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.editProfileTitle), findsOneWidget);
      expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
      expect(find.text(AppStrings.phoneNumberLabel), findsOneWidget);
      expect(find.text(AppStrings.streetAddressLabel), findsNothing);
      expect(find.text(AppStrings.saveProfileButton), findsOneWidget);

      await tester.tap(find.text(AppStrings.cancelButtonLabel));
      await tester.pumpAndSettle();

      // 2. Delivery Address row opens Update Delivery Address dialog with ONLY Address
      final addressTile = find.text(AppStrings.deliveryAddressTitle);
      await tester.scrollUntilVisible(
        addressTile,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(addressTile);
      await tester.pumpAndSettle();
      await tester.tap(addressTile);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.editAddressDialogTitle), findsOneWidget);
      expect(find.text(AppStrings.streetAddressLabel), findsOneWidget);
      expect(find.text(AppStrings.fullNameLabel), findsNothing);
      expect(find.text(AppStrings.phoneNumberLabel), findsNothing);
      expect(find.text(AppStrings.saveAddressButton), findsOneWidget);
    },
  );

  testWidgets(
    'AccountPage toggles live localization between English and Bangla',
    (WidgetTester tester) async {
      AppStrings.setLocale(const Locale('en'));
      addTearDown(() => AppStrings.setLocale(const Locale('en')));

      await tester.pumpWidget(
        ValueListenableBuilder<Locale>(
          valueListenable: AppStrings.localeNotifier,
          builder: (context, locale, _) {
            return MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AccountPage(key: ValueKey('l10n-switch')),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Starts in English
      expect(find.text('My Orders'), findsOneWidget);
      expect(find.text('App Preferences'), findsOneWidget);

      // Scroll down to App Preferences Language pill and tap বাংলা
      final banglaPill = find.text('বাংলা');
      await tester.scrollUntilVisible(
        banglaPill,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(banglaPill);
      await tester.pumpAndSettle();
      await tester.tap(banglaPill);
      await tester.pumpAndSettle();

      // UI switches live to natural Bengali strings + nav bar label
      expect(find.text('অ্যাপ পছন্দসমূহ'), findsOneWidget);
      expect(find.text('ভাষা'), findsOneWidget);
      expect(find.text('হোম'), findsOneWidget);
      expect(find.text('কার্ট'), findsOneWidget);
      expect(find.text('অ্যাকাউন্ট'), findsOneWidget);

      // Scroll back up to verify header & orders hub also updated in Bangla
      final ordersHeader = find.text('আমার অর্ডারসমূহ');
      await tester.scrollUntilVisible(
        ordersHeader,
        -200.0,
        scrollable: find.byType(Scrollable).first,
      );
      expect(ordersHeader, findsOneWidget);

      // Switch back to English
      final englishPill = find.text('English');
      await tester.scrollUntilVisible(
        englishPill,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(englishPill);
      await tester.pumpAndSettle();
      await tester.tap(englishPill);
      await tester.pumpAndSettle();

      expect(find.text('App Preferences'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
    },
  );

  testWidgets(
    'AccountPage toggles live theme between Light, Dark, and System modes',
    (WidgetTester tester) async {
      AppTheme.setThemeMode(ThemeMode.light);
      addTearDown(() => AppTheme.setThemeMode(ThemeMode.light));

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: AppTheme.themeModeNotifier,
          builder: (context, themeMode, _) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AccountPage(key: ValueKey('theme-switch')),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Starts in Light Mode
      expect(AppTheme.currentThemeMode, ThemeMode.light);
      final initialScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(initialScaffold.backgroundColor, AppColors.backgroundLight);
      expect(find.text(AppStrings.lightModeLabel), findsOneWidget);

      // Scroll to Dark Mode toggle icon and tap
      final darkIcon = find.byIcon(Icons.dark_mode_outlined);
      await tester.scrollUntilVisible(
        darkIcon,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(darkIcon);
      await tester.pumpAndSettle();
      await tester.tap(darkIcon);
      await tester.pumpAndSettle();

      expect(AppTheme.currentThemeMode, ThemeMode.dark);
      final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(darkScaffold.backgroundColor, AppColors.backgroundDark);
      expect(
        find.descendant(
          of: find.byType(AccountPreferencesCard),
          matching: find.text(AppStrings.darkModeLabel),
        ),
        findsOneWidget,
      );

      // Switch to System Mode
      final systemIcon = find.byIcon(Icons.devices_outlined);
      await tester.ensureVisible(systemIcon);
      await tester.pumpAndSettle();
      await tester.tap(systemIcon);
      await tester.pumpAndSettle();

      expect(AppTheme.currentThemeMode, ThemeMode.system);
      expect(
        find.descendant(
          of: find.byType(AccountPreferencesCard),
          matching: find.text(AppStrings.systemModeLabel),
        ),
        findsOneWidget,
      );

      // Switch back to Light Mode
      final lightIcon = find.byIcon(Icons.wb_sunny_outlined);
      await tester.ensureVisible(lightIcon);
      await tester.pumpAndSettle();
      await tester.tap(lightIcon);
      await tester.pumpAndSettle();

      expect(AppTheme.currentThemeMode, ThemeMode.light);
      final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(lightScaffold.backgroundColor, AppColors.backgroundLight);
      expect(
        find.descendant(
          of: find.byType(AccountPreferencesCard),
          matching: find.text(AppStrings.lightModeLabel),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'CheckoutPage pre-fills info, supports Division/District/Upazila cascading, overwrite, reset & validation',
    (WidgetTester tester) async {
      final sampleProduct = ProductModel.fallbackProducts.first;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CheckoutPage(
            args: CheckoutArgs(
              items: [CheckoutItem(product: sampleProduct, quantity: 1)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pre-filled with parsed default Bangladesh address (Dhaka -> Dhaka -> Dhanmondi)
      expect(find.byKey(const Key('checkout_recipient_name')), findsOneWidget);
      expect(find.byKey(const Key('checkout_recipient_phone')), findsOneWidget);
      expect(find.text('Dhanmondi'), findsOneWidget);
      expect(find.byKey(const Key('checkout_reset_address')), findsNothing);

      // Overwrite Recipient Name & Phone
      await tester.enterText(
        find.byKey(const Key('checkout_recipient_name')),
        'Karim Uddin',
      );
      await tester.enterText(
        find.byKey(const Key('checkout_recipient_phone')),
        '01812345678',
      );
      await tester.pumpAndSettle();

      // Reset pill appears once overwritten
      expect(find.byKey(const Key('checkout_reset_address')), findsOneWidget);

      // Change Division: Dhaka -> Chattogram
      await tester.tap(find.byKey(const ValueKey('division-Dhaka')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chattogram').last);
      await tester.pumpAndSettle();

      // Change District: Chattogram -> Cox's Bazar
      await tester.tap(
        find.byKey(const ValueKey('district-Chattogram-Chattogram')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text("Cox's Bazar").last);
      await tester.pumpAndSettle();

      // Change Upazila: Cox's Bazar Sadar -> Teknaf
      await tester.tap(
        find.byKey(
          const ValueKey("upazila-Chattogram-Cox's Bazar-Cox's Bazar Sadar"),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teknaf').last);
      await tester.pumpAndSettle();

      // Enter exact location after Upazila
      final exactField = find.byKey(const Key('checkout_exact_location'));
      await tester.ensureVisible(exactField);
      await tester.pumpAndSettle();
      await tester.enterText(exactField, 'Main Road, Ward 3, Teknaf Bazar');
      await tester.pumpAndSettle();

      // Verify assembled full address preview includes Exact Location + Upazila + District + Division
      expect(
        find.descendant(
          of: find.byKey(const Key('checkout_address_preview')),
          matching: find.textContaining(
            "Main Road, Ward 3, Teknaf Bazar, Teknaf, Cox's Bazar, Chattogram Division",
          ),
        ),
        findsOneWidget,
      );

      // Clearing exact location blocks Place Order with validation error
      await tester.enterText(exactField, '');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(AppStrings.placeOrderButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.exactLocationRequiredError), findsOneWidget);

      // Tapping Reset restores original saved profile address (Dhanmondi)
      final resetBtn = find.byKey(const Key('checkout_reset_address'));
      await tester.ensureVisible(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();

      expect(find.text('Dhanmondi'), findsOneWidget);
      expect(find.byKey(const Key('checkout_reset_address')), findsNothing);
    },
  );
}
