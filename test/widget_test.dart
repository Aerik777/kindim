import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/app.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/database_provider.dart';
import 'package:kindim/features/product/manual_product_form.dart';
import 'package:kindim/features/product/off_product_source.dart';
import 'package:kindim/features/product/product_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockOffProductSource extends Mock implements OffProductSource {}

void main() {
  late MockOffProductSource off;

  /// Starts the app with an in-memory database and a fake Open Food Facts.
  Future<void> startApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    off = MockOffProductSource();
    when(() => off.fetch(any())).thenAnswer((_) async => null);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          offProductSourceProvider.overrideWithValue(off),
        ],
        child: const KindimApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls the product form until [label]'s field is built, then types.
  Future<void> fill(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextFormField, label);
    await tester.scrollUntilVisible(
      field,
      150,
      scrollable: find
          .descendant(
            of: find.byType(ManualProductForm),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(field, text);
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
    expect(find.text('No scans yet. Scan your first product!'), findsOneWidget);

    // Switching tabs works
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Purchases')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Purchases screen — coming soon'), findsOneWidget);
  });

  testWidgets('Manual entry checks the barcode', (tester) async {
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
  });

  testWidgets('Unknown product: add it, see details, then find it in '
      'Recent scans', (tester) async {
    await startApp(tester);

    await tester.ensureVisible(find.text('Enter barcode manually'));
    await tester.tap(find.text('Enter barcode manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8901058000290');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();

    // Not in Open Food Facts -> the manual form opens.
    expect(
      find.textContaining("We couldn't find this product"),
      findsOneWidget,
    );
    await fill(tester, 'Product name *', 'Wai Wai Noodles');
    await tester.ensureVisible(find.text('Category *'));
    await tester.tap(find.text('Category *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Instant food').last);
    await tester.pumpAndSettle();
    await fill(tester, 'of which sugars', '3');

    // Sugars can't exceed carbohydrate.
    await fill(tester, 'Carbohydrate', '2');
    await tester.ensureVisible(find.text('Save product'));
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();
    expect(find.text("Can't be more than carbohydrate"), findsOneWidget);

    await fill(tester, 'Carbohydrate', '60');
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    // Details screen with a Low sugar light.
    expect(find.text('Wai Wai Noodles'), findsOneWidget);
    expect(find.text('Added by you'), findsOneWidget);
    expect(find.text('Traffic lights (per 100 g)'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);

    // Back on Scan, it's in Recent scans.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Wai Wai Noodles'), findsOneWidget);
    expect(find.textContaining('Just now'), findsOneWidget);
  });
}
