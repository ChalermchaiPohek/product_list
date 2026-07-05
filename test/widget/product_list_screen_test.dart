import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_list/models/category.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/models/product_list.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/ui/screens/product_list_screen.dart';
import 'package:provider/provider.dart';

class _MockProductServices extends Mock implements ProductServices {}

/// 20 products starting at [start], titled "Product N" with no thumbnail (so no
/// network image is fetched during the test).
List<Product> _page(int start) => List.generate(
      20,
      (i) => Product(id: start + i, title: 'Product ${start + i}', category: 'misc', price: 1),
    );

void main() {
  // Keep tests offline: use the fallback font instead of fetching from Google.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late _MockProductServices service;

  setUp(() {
    service = _MockProductServices();
    when(() => service.getAllCategory()).thenAnswer((_) async => <Category>[]);
    when(() => service.getTotalProduct(skip: 0, limit: 20))
        .thenAnswer((_) async => ProductList(products: _page(1), total: 40));
    when(() => service.getTotalProduct(skip: 20, limit: 20))
        .thenAnswer((_) async => ProductList(products: _page(21), total: 40));
  });

  Widget buildApp() => Provider<ProductServices>.value(
        value: service,
        child: const MaterialApp(home: ProductListScreen()),
      );

  testWidgets('loads the first page, then pages in the next on scroll',
      (tester) async {
    await tester.pumpWidget(buildApp());

    // First frame shows the loading skeletons; let the initial fetch resolve.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Page one is on screen.
    expect(find.text('Product 1'), findsOneWidget);
    verify(() => service.getTotalProduct(skip: 0, limit: 20)).called(1);
    // Page two has not been requested yet.
    verifyNever(() => service.getTotalProduct(skip: 20, limit: 20));

    // The main (vertical) list lives inside the RefreshIndicator; the header's
    // category chips are a separate horizontal list.
    final mainList = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );

    // Drag to the bottom to cross the load-more threshold.
    await tester.drag(mainList, const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Load-more fired exactly once and appended page two.
    verify(() => service.getTotalProduct(skip: 20, limit: 20)).called(1);

    await tester.scrollUntilVisible(find.text('Product 21'), 400,
        scrollable: mainList);
    expect(find.text('Product 21'), findsOneWidget);
  });

  testWidgets('does not page past the total', (tester) async {
    // Only 20 products total ⇒ no second page, no load-more footer.
    when(() => service.getTotalProduct(skip: 0, limit: 20))
        .thenAnswer((_) async => ProductList(products: _page(1), total: 20));

    await tester.pumpWidget(buildApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final mainList = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    await tester.drag(mainList, const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    verifyNever(() => service.getTotalProduct(skip: 20, limit: 20));
  });
}
