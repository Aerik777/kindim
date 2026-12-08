import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kindim/app.dart';

void main() {
  testWidgets('App opens on Scan and switches tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KindimApp()));
    await tester.pumpAndSettle();

    // The 4 tabs from plans.md §6.3
    final navBar = find.byType(NavigationBar);
    for (final label in ['Scan', 'Purchases', 'Insights', 'Profile']) {
      expect(
        find.descendant(of: navBar, matching: find.text(label)),
        findsOneWidget,
      );
    }

    // Scan is the home screen
    expect(find.text('Point your camera at a barcode'), findsOneWidget);
    expect(find.text('Recent scans'), findsOneWidget);

    // Switching tabs works
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Purchases')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Purchases screen — coming soon'), findsOneWidget);
  });
}
