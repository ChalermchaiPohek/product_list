import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:product_list/main.dart' as app;
import 'package:product_list/ui/widgets/product_row.dart';

/// Pumps in bounded steps until [finder] matches, or fails after [timeout].
///
/// The splash spinner and catalog shimmer are infinite animations, so
/// pumpAndSettle would never return — poll instead.
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for: ${finder.description}');
}

/// Launches the app and waits for the catalog ("Discover") to load.
Future<void> _launchToCatalog(WidgetTester tester) async {
  app.main();
  await tester.pump();
  await _pumpUntil(tester, find.text('Discover'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splash hands off to the product catalog', (tester) async {
    await _launchToCatalog(tester);
    expect(find.text('Discover'), findsOneWidget);
  });

  testWidgets('opening a product shows its detail, and back returns to catalog',
      (tester) async {
    await _launchToCatalog(tester);

    // Open the first product in the list.
    await _pumpUntil(tester, find.byType(ProductRow));
    await tester.tap(find.byType(ProductRow).first);

    // The detail screen's spec cards carry static labels.
    await _pumpUntil(tester, find.text('Brand'));
    expect(find.text('Ships'), findsOneWidget);

    // Back returns to the catalog.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await _pumpUntil(tester, find.text('Discover'));
    expect(find.text('Discover'), findsOneWidget);
  });

  testWidgets('scrolling the catalog pages in more products', (tester) async {
    await _launchToCatalog(tester);
    await _pumpUntil(tester, find.byType(ProductRow));

    // The main (vertical) list; the header chips are a separate horizontal one.
    final mainList = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );

    // Drag toward the bottom to cross the load-more threshold. The footer
    // spinner ("Loading more products…") appears while page two is fetched,
    // confirming paging fired against the live API.
    await tester.drag(mainList, const Offset(0, -4000));
    await _pumpUntil(tester, find.text('Loading more products…'));
    expect(find.text('Loading more products…'), findsOneWidget);
  });

  testWidgets('searching from the catalog shows results', (tester) async {
    await _launchToCatalog(tester);

    // Open the search screen from the header search bar.
    await tester.tap(find.text('Search products'));
    await _pumpUntil(tester, find.text('Search the catalog'));

    // Type a query and wait for the results to arrive (debounce + network).
    await tester.enterText(find.byType(TextField), 'phone');
    await _pumpUntil(tester, find.byType(ProductRow));
    expect(find.byType(ProductRow), findsWidgets);
  });
}
