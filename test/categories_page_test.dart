import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_bazar/core/constants/app_strings.dart';
import 'package:online_bazar/features/categories/presentation/pages/categories_page.dart';

void main() {
  testWidgets('CategoriesPage renders departments and filters products by category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CategoriesPage(),
      ),
    );

    // Wait for async fallback data load
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.browseCategoriesTitle), findsWidgets);
    expect(find.text(AppStrings.browseCategoriesSubtitle), findsOneWidget);
    expect(find.text(AppStrings.departmentsSectionTitle), findsOneWidget);
    expect(find.text(AppStrings.catElectronics), findsWidgets);
    expect(find.text(AppStrings.catGroceries), findsWidgets);

    // Tap on Electronics department card
    final electronicsCard = find.text(AppStrings.catElectronics).first;
    await tester.ensureVisible(electronicsCard);
    await tester.tap(electronicsCard);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('${AppStrings.catElectronics} ${AppStrings.productsInSuffix}'),
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('${AppStrings.catElectronics} ${AppStrings.productsInSuffix}'),
      findsOneWidget,
    );

    // Scroll back up to tap Home & Kitchen (currently empty in fallback seed)
    await tester.scrollUntilVisible(
      find.text(AppStrings.catHomeKitchen).first,
      -200.0,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(AppStrings.catHomeKitchen).first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(AppStrings.emptyCategoryTitle),
      200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppStrings.emptyCategoryTitle), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.browseAllCategoriesButton));
    await tester.tap(find.text(AppStrings.browseAllCategoriesButton));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(AppStrings.allProductsLabel),
      -200.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppStrings.allProductsLabel), findsOneWidget);
  });
}
