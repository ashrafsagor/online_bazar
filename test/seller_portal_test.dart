import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:online_bazar/core/theme/app_colors.dart';
import 'package:online_bazar/core/theme/app_theme.dart';
import 'package:online_bazar/features/seller/data/repositories/seller_repository.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_dashboard_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_order_details_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_orders_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_product_form_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_products_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_shop_profile_page.dart';
import 'package:online_bazar/features/seller/presentation/pages/seller_shop_setup_page.dart';
import 'package:online_bazar/l10n/app_localizations.dart';

Widget _wrapTestApp(Widget child) {
  return ValueListenableBuilder<Locale>(
    valueListenable: AppStrings.localeNotifier,
    builder: (context, locale, _) {
      return ValueListenableBuilder<ThemeMode>(
        valueListenable: AppTheme.themeModeNotifier,
        builder: (context, themeMode, _) {
          return MaterialApp(
            locale: locale,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          );
        },
      );
    },
  );
}

void main() {
  setUp(() {
    SellerRepository.resetSession();
    AppStrings.setLocale(const Locale('en'));
    AppTheme.setThemeMode(ThemeMode.light);
  });

  tearDown(() {
    SellerRepository.resetSession();
    AppStrings.setLocale(const Locale('en'));
    AppTheme.setThemeMode(ThemeMode.light);
  });

  testWidgets('SellerShopSetupPage renders 3-step onboarding wizard, validates steps, and supports photo picker & skip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrapTestApp(const SellerShopSetupPage()));
    await tester.pumpAndSettle();

    // Step 1 of 3: Store Identity & Contact
    expect(find.text('Open Your Seller Shop'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Launch Your Store on Online Bazar'), findsOneWidget);
    expect(find.text('Select one'), findsOneWidget);
    expect(find.text('+880'), findsOneWidget);

    // Validation blocks Step 1 if Shop Name / Phone are empty
    await tester.tap(find.byKey(const Key('setup_next_step_button')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.nameRequiredError), findsWidgets);

    // Fill Step 1 and advance to Step 2
    await tester.enterText(
      find.byKey(const Key('setup_shop_name')),
      'Bengal Organic Hub',
    );
    await tester.enterText(
      find.byKey(const Key('setup_shop_phone')),
      '1712345678',
    );
    await tester.tap(find.byKey(const Key('setup_next_step_button')));
    await tester.pumpAndSettle();

    // Step 2 of 3: Pickup Address
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.text(AppStrings.pickupAddressLabel), findsOneWidget);

    // Validation blocks Step 2 if exact street address is empty
    await tester.tap(find.byKey(const Key('setup_next_step_button')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.exactLocationRequiredError), findsOneWidget);

    // Fill Pickup Address and advance to Step 3
    await tester.enterText(
      find.byKey(const Key('setup_pickup_address')),
      'Shop 14, Krishi Market',
    );
    await tester.tap(find.byKey(const Key('setup_next_step_button')));
    await tester.pumpAndSettle();

    // Step 3 of 3: Optional Photos (Logo & Banner) + Skip option
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Store Cover Banner'), findsOneWidget);
    expect(find.text('Shop Logo / Avatar'), findsOneWidget);
    expect(find.byKey(const Key('setup_skip_photos_button')), findsOneWidget);
    expect(find.text('Create Shop & Go to Dashboard'), findsOneWidget);

    // Tapping Logo Picker opens upload options sheet (Gallery / Camera / URL)
    final logoPicker = find.byKey(const Key('shop_logo_picker'));
    await tester.ensureVisible(logoPicker);
    await tester.pumpAndSettle();
    await tester.tap(logoPicker);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseFromGalleryLabel), findsOneWidget);
    expect(find.text(AppStrings.takePhotoCameraLabel), findsOneWidget);
    expect(find.text(AppStrings.pasteImageUrlLabel), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Tapping Banner Picker also opens upload options sheet (Gallery / Camera / URL)
    final bannerPicker = find.byKey(const Key('shop_banner_picker'));
    await tester.scrollUntilVisible(
      bannerPicker,
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(bannerPicker);
    await tester.pumpAndSettle();
    await tester.tap(bannerPicker);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseFromGalleryLabel), findsOneWidget);
    expect(find.text(AppStrings.takePhotoCameraLabel), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
  });

  testWidgets('SellerDashboardPage renders KPIs and accepts incoming order', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrapTestApp(const SellerDashboardPage()));
    await tester.pumpAndSettle();

    expect(find.text('Fresh Valley Agro'), findsOneWidget);
    expect(find.text('৳12,450'), findsOneWidget);
    expect(find.text('Pending Orders'), findsOneWidget);

    final orderFinder = find.textContaining('#OB-2481');
    await tester.scrollUntilVisible(
      orderFinder,
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(orderFinder, findsOneWidget);

    // Accept pending order #OB-2481
    final acceptBtn = find.text('Accept Order');
    await tester.scrollUntilVisible(
      acceptBtn,
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(acceptBtn);
    await tester.pumpAndSettle();
    await tester.tap(acceptBtn);
    await tester.pumpAndSettle();

    // Pending action button disappears once order transitions to Processing
    expect(find.text('Accept Order'), findsNothing);
  });

  testWidgets('SellerProductsPage & SellerOrdersPage filter items cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrapTestApp(const SellerProductsPage()));
    await tester.pumpAndSettle();

    expect(find.text('My Products'), findsOneWidget);
    expect(find.text('Fresh Bogura Potatoes'), findsOneWidget);

    await tester.tap(find.textContaining('Low Stock ('));
    await tester.pumpAndSettle();

    expect(find.text('Premium Miniket Rice (5 kg)'), findsOneWidget);
    expect(find.text('Fresh Bogura Potatoes'), findsNothing);

    // Verify SellerProductFormPage opens cleanly & photo picker sheet works
    await tester.pumpWidget(_wrapTestApp(const SellerProductFormPage()));
    await tester.pumpAndSettle();
    expect(find.text('Add New Product'), findsOneWidget);
    expect(find.text('Publish Product'), findsOneWidget);

    await tester.tap(find.text(AppStrings.addPhotoAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseFromGalleryLabel), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Verify SellerOrdersPage renders and filters orders
    await tester.pumpWidget(_wrapTestApp(const SellerOrdersPage()));
    await tester.pumpAndSettle();
    expect(find.text('Store Orders'), findsOneWidget);
    expect(find.text('Rahim Ahmed'), findsOneWidget);
  });

  testWidgets(
    'SellerOrderDetailsPage & SellerShopProfilePage support payout, l10n & dark mode',
    (WidgetTester tester) async {
      final orders = await SellerRepository().fetchSellerOrders();
      await tester.pumpWidget(
        _wrapTestApp(SellerOrderDetailsPage(record: orders.first)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fulfillment Status'), findsOneWidget);
      final payoutFinder = find.text('Net Seller Payout');
      await tester.scrollUntilVisible(
        payoutFinder,
        200.0,
        scrollable: find.byType(Scrollable).first,
      );
      expect(payoutFinder, findsOneWidget);
      expect(find.textContaining('1,378'), findsOneWidget);

      await tester.pumpWidget(_wrapTestApp(const SellerShopProfilePage()));
      await tester.pumpAndSettle();

      expect(find.text('Shop Profile & Settings'), findsOneWidget);
      expect(find.text('Verified Store'), findsOneWidget);

      // Switch to Dark Mode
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

      // Switch Language to বাংলা
      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();
      expect(find.text('শপ প্রোফাইল ও সেটিংস'), findsOneWidget);
    },
  );
}
