import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kindim/app.dart';

void main() {
  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KindimApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('App opens on Scan and switches tabs', (tester) async {
    await startApp(tester);

    // The 4 tabs from plans.md §6.3
    final navBar = find.byType(NavigationBar);
    for (final label in ['Scan', 'Purchases', 'Insights', 'Profile']) {
      expect(
        find.descendant(of: navBar, matching: find.text(label)),
        findsOneWidget,
      );
    }

    // Scan is the home screen; the camera waits for the user.
    expect(find.text('Point your camera at a barcode'), findsOneWidget);
    expect(find.text('Start camera'), findsOneWidget);
    expect(find.text('Recent scans'), findsOneWidget);

    // Switching tabs works
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Purchases')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Purchases screen — coming soon'), findsOneWidget);
  });

  testWidgets('Manual entry checks the barcode and opens the product', (
    tester,
  ) async {
    await startApp(tester);

    await tester.ensureVisible(find.text('Enter barcode manually'));
    await tester.tap(find.text('Enter barcode manually'));
    await tester.pumpAndSettle();
    expect(find.text('Enter barcode'), findsOneWidget);

    // Wrong check digit
    await tester.enterText(find.byType(TextFormField), '4006381333932');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();
    expect(
      find.text("That number isn't a valid barcode. Check for typos."),
      findsOneWidget,
    );

    // Too short
    await tester.enterText(find.byType(TextFormField), '12345');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();
    expect(find.text('Barcodes have 8, 12, 13 or 14 digits'), findsOneWidget);

    // Valid
    await tester.enterText(find.byType(TextFormField), '8901058000290');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();
    expect(
      find.text('Product 8901058000290 screen — coming soon'),
      findsOneWidget,
    );
  });
}
