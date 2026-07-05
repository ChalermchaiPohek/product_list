import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:product_list/ui/widgets/wm_icon_button.dart';
import 'package:product_list/ui/widgets/wm_search_pill.dart';
import 'package:product_list/ui/widgets/wm_states.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('WmSpinner shows a progress indicator', (tester) async {
    await tester.pumpWidget(_wrap(const WmSpinner()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  group('WmRetryButton', () {
    testWidgets('default variant shows the label + refresh icon and fires onTap',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(_wrap(WmRetryButton(onTap: () => tapped = true)));

      expect(find.text('Try again'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);

      await tester.tap(find.text('Try again'));
      expect(tapped, isTrue);
    });

    testWidgets('dense variant hides the icon and honours a custom label',
        (tester) async {
      await tester.pumpWidget(_wrap(
        WmRetryButton(onTap: () {}, dense: true, label: 'Retry'),
      ));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsNothing);
    });
  });

  testWidgets('WmSearchPill renders child + trailing and fires onTap',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(_wrap(WmSearchPill(
      onTap: () => tapped = true,
      trailing: const Icon(Icons.close),
      child: const Text('Search products'),
    )));

    expect(find.text('Search products'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget); // leading icon
    expect(find.byIcon(Icons.close), findsOneWidget); // trailing slot

    await tester.tap(find.byType(WmSearchPill));
    expect(tapped, isTrue);
  });

  testWidgets('WmIconButton shows its icon and fires onTap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(_wrap(
      WmIconButton(icon: Icons.arrow_back_ios_new, onTap: () => tapped = true),
    ));

    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);

    await tester.tap(find.byType(WmIconButton));
    expect(tapped, isTrue);
  });
}
