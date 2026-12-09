import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/app.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/database_provider.dart';
import 'package:kindim/features/expiry/expiry_ocr.dart';
import 'package:kindim/features/expiry/reminders.dart';
import 'package:kindim/features/product/manual_product_form.dart';
import 'package:kindim/features/product/off_product_source.dart';
import 'package:kindim/features/product/product_repository.dart';
import 'package:kindim/features/settings/settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

class MockOffProductSource extends Mock implements OffProductSource {}

/// Returns fixed text instead of taking a photo.
class FakeTextReader implements ExpiryTextReader {
  String? text;

  @override
  Future<String?> captureAndRead() async => text;
}

void main() {
  late MockOffProductSource off;
  late FakeReminders reminders;
  late FakeTextReader textReader;

  /// Starts the app with an in-memory database and fakes for Open Food
  /// Facts, notifications and the camera.
  Future<void> startApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'date_display': 'ad'});
    final prefs = await SharedPreferences.getInstance();
    off = MockOffProductSource();
    when(() => off.fetch(any())).thenAnswer((_) async => null);
    reminders = FakeReminders();
    textReader = FakeTextReader();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      // Unmount first so Drift's stream queries are cancelled, then close.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          offProductSourceProvider.overrideWithValue(off),
          sharedPreferencesProvider.overrideWithValue(prefs),
          remindersProvider.overrideWithValue(reminders),
          expiryTextReaderProvider.overrideWithValue(textReader),
        ],
        child: const KindimApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder formScrollable() => find
      .descendant(
        of: find.byType(ManualProductForm),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Scrolls the product form so [finder] is on screen.
  Future<void> showInForm(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  /// Scrolls to the end of the product form (expiry section, Save button).
  Future<void> formBottom(WidgetTester tester) async {
    // A focused field keeps scrolling itself back into view.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(formScrollable(), const Offset(0, -5000));
    await tester.pumpAndSettle();
  }

  /// Scrolls the product form to [label]'s field, then types.
  Future<void> fill(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextFormField, label);
    await showInForm(tester, field);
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
    expect(find.textContaining('No purchases yet'), findsOneWidget);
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
    await formBottom(tester);
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();
    expect(find.text("Can't be more than carbohydrate"), findsOneWidget);

    await fill(tester, 'Carbohydrate', '60');
    await formBottom(tester);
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

  testWidgets('Buy a product: price check, scan the expiry date, see it in '
      'Purchases, then mark it consumed', (tester) async {
    await startApp(tester);

    // Add an unknown product by hand.
    await tester.ensureVisible(find.text('Enter barcode manually'));
    await tester.tap(find.text('Enter barcode manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8901058000290');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();
    await fill(tester, 'Product name *', 'Wai Wai Noodles');
    await tester.ensureVisible(find.text('Category *'));
    await tester.tap(find.text('Category *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Instant food').last);
    await tester.pumpAndSettle();
    await fill(tester, 'Pack size', '75');
    await fill(tester, 'Salt', '2.4'); // scrolls to the bottom of the form
    await formBottom(tester);
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    // No profile yet: the details screen invites the user to set one up.
    expect(find.text('Set up profile'), findsOneWidget);

    // Let the "Product saved" snackbar go away; it covers the buy button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I bought this'));
    await tester.pumpAndSettle();
    expect(find.text('Add to purchases'), findsOneWidget);

    // Price must be a positive number.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total price (optional)'),
      '0',
    );
    await tester.ensureVisible(find.text('Add to purchases'));
    await tester.tap(find.text('Add to purchases'));
    await tester.pumpAndSettle();
    expect(find.text('Must be more than 0'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total price (optional)'),
      '50',
    );

    // "Scan date" reads MFD and EXP; the user confirms the EXP date.
    final now = DateTime.now();
    final exp = DateTime(now.year, now.month, now.day + 10);
    String dmy(DateTime d) => '${d.day}/${d.month}/${d.year}';
    textReader.text =
        'MFD: ${dmy(DateTime(now.year, now.month - 1, 1))}\nEXP: ${dmy(exp)}';
    await tester.ensureVisible(find.text('Scan date'));
    await tester.tap(find.text('Scan date'));
    await tester.pumpAndSettle();
    expect(find.text('Is this the expiry date?'), findsOneWidget);
    expect(find.textContaining('MFD'), findsOneWidget);
    await tester.tap(find.text('Use this date'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add to purchases'));
    await tester.tap(find.text('Add to purchases'));
    await tester.pumpAndSettle();
    expect(find.text('Added to purchases'), findsOneWidget);

    // Asked for notification permission once; reminders scheduled.
    expect(reminders.permissionRequests, 1);
    expect(reminders.scheduled, hasLength(1));

    // It's in Purchases as Safe, 10 days away.
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('Safe (1)'), findsOneWidget);
    expect(find.text('Wai Wai Noodles'), findsOneWidget);
    expect(find.textContaining('Rs 50'), findsOneWidget);

    // Swipe right: consumed, and it leaves the list.
    await tester.drag(find.text('Wai Wai Noodles'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('marked as consumed'), findsOneWidget);
    expect(find.text('Safe (1)'), findsNothing);
  });

  testWidgets('Adding a product with an expiry date adds it to Purchases '
      'and schedules a reminder', (tester) async {
    await startApp(tester);

    await tester.ensureVisible(find.text('Enter barcode manually'));
    await tester.tap(find.text('Enter barcode manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8901058000290');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();

    await fill(tester, 'Product name *', 'Fresh Milk');
    await tester.ensureVisible(find.text('Category *'));
    await tester.tap(find.text('Category *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dairy').last);
    await tester.pumpAndSettle();
    await fill(tester, 'Salt', '0.1'); // scrolls to the end of the form

    // The expiry section is on the form; scan the printed date.
    final now = DateTime.now();
    final exp = DateTime(now.year, now.month, now.day + 2);
    textReader.text = 'USE BY ${exp.day}/${exp.month}/${exp.year}';
    await formBottom(tester);
    await tester.tap(find.text('Scan date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this date'));
    await tester.pumpAndSettle();

    await formBottom(tester);
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();
    expect(find.textContaining('added to Purchases'), findsOneWidget);
    expect(reminders.permissionRequests, 1);
    expect(reminders.scheduled, hasLength(1));

    // It shows in Purchases as expiring soon.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Purchases'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expiring soon (1)'), findsOneWidget);
    expect(find.text('Fresh Milk'), findsOneWidget);
    expect(find.textContaining('Use within 2 days'), findsOneWidget);
  });

  testWidgets('Adding a product without a date does not add a purchase', (
    tester,
  ) async {
    await startApp(tester);
    await tester.ensureVisible(find.text('Enter barcode manually'));
    await tester.tap(find.text('Enter barcode manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '8901058000290');
    await tester.tap(find.text('Look up'));
    await tester.pumpAndSettle();
    await fill(tester, 'Product name *', 'Biscuits');
    await tester.ensureVisible(find.text('Category *'));
    await tester.tap(find.text('Category *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snacks').last);
    await tester.pumpAndSettle();
    await fill(tester, 'Salt', '0.5');
    await formBottom(tester);
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    expect(find.text('Product saved'), findsOneWidget);
    expect(reminders.scheduled, isEmpty);
    expect(reminders.permissionRequests, 0);
  });

  testWidgets('The camera can be closed again', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Start camera'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Start camera'), findsNothing);

    await tester.tap(find.byTooltip('Close camera'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Start camera'), findsOneWidget);
  });
}
