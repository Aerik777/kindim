import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/features/purchases/expiry_chip.dart';
import 'package:kindim/features/purchases/expiry_status.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('every status has its own label and icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [for (final s in ExpiryStatus.values) ExpiryChip(s)],
          ),
        ),
      ),
    );

    for (final (label, icon) in [
      ('Expired', Icons.dangerous_outlined),
      ('Past best before', Icons.warning_amber_rounded),
      ('Expiring soon', Icons.schedule),
      ('Safe', Icons.check_circle_outline),
      ('No date', Icons.help_outline),
    ]) {
      expect(find.text(label), findsOneWidget);
      expect(find.byIcon(icon), findsOneWidget);
    }

    // Colours differ between statuses, and icons back them up.
    final colors = ExpiryStatus.values.map((s) => s.color).toSet();
    expect(colors, hasLength(ExpiryStatus.values.length));
  });
}
