import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/models/product.dart';
import 'package:product_list/ui/widgets/product_row.dart';
import 'package:product_list/ui/widgets/wm_states.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  // Keep tests offline: use the fallback font instead of fetching from Google.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('ProductRow', () {
    testWidgets('renders the product details', (tester) async {
      final product = Product(
        id: 1,
        title: 'Wireless Headphones',
        category: 'audio',
        price: 129.99,
        rating: 4.6,
      );

      await tester.pumpWidget(_wrap(ProductRow(product: product, onTap: () {})));

      expect(find.text('Wireless Headphones'), findsOneWidget);
      expect(find.text('AUDIO'), findsOneWidget); // category is upper-cased
      expect(find.text('\$129.99'), findsOneWidget);
      expect(find.text('4.6'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      final product = Product(id: 1, title: 'Item', category: 'misc', price: 1);

      await tester.pumpWidget(
        _wrap(ProductRow(product: product, onTap: () => tapped = true)),
      );
      await tester.tap(find.byType(ProductRow));

      expect(tapped, isTrue);
    });

    testWidgets('shows a discount badge when showDiscount is set (default)',
        (tester) async {
      final product = Product(
        id: 1, title: 'x', category: 'a', price: 10, discountPercentage: 18,
      );

      await tester.pumpWidget(_wrap(ProductRow(product: product, onTap: () {})));

      expect(find.text('-18%'), findsOneWidget);
    });

    testWidgets('hides the discount badge when showDiscount is false',
        (tester) async {
      final product = Product(
        id: 1, title: 'x', category: 'a', price: 10, discountPercentage: 18,
      );

      await tester.pumpWidget(_wrap(
        ProductRow(product: product, showDiscount: false, onTap: () {}),
      ));

      expect(find.text('-18%'), findsNothing);
    });

    testWidgets('falls back to a placeholder icon when there is no thumbnail',
        (tester) async {
      final product = Product(id: 1, title: 'x', category: 'a', price: 1);

      await tester.pumpWidget(_wrap(ProductRow(product: product, onTap: () {})));

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });

    testWidgets('uses the singular "review" for a single review',
        (tester) async {
      final product = Product(
        id: 1, title: 'x', category: 'a', price: 1,
        reviews: [Review(rating: 5)],
      );

      await tester.pumpWidget(_wrap(ProductRow(product: product, onTap: () {})));

      expect(find.text('· 1 review'), findsOneWidget);
    });
  });

  group('WmErrorState', () {
    testWidgets('shows the title/message and fires the retry callback',
        (tester) async {
      var retried = false;

      await tester.pumpWidget(_wrap(
        WmErrorState(
          title: 'Something went wrong',
          message: 'Check your connection.',
          onRetry: () => retried = true,
        ),
      ));

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Check your connection.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
    });
  });

  group('WmEmptyState', () {
    testWidgets('shows the title, message and footer', (tester) async {
      await tester.pumpWidget(_wrap(
        const WmEmptyState(
          title: 'No matches found',
          message: 'Try another keyword.',
          footer: Text('shortcut'),
        ),
      ));

      expect(find.text('No matches found'), findsOneWidget);
      expect(find.text('Try another keyword.'), findsOneWidget);
      expect(find.text('shortcut'), findsOneWidget);
    });
  });
}
