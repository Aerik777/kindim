import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/database_provider.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/expiry/reminders.dart';
import 'package:kindim/features/product/product_details_view.dart';
import 'package:kindim/features/settings/settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  Future<void> pumpDetails(
    WidgetTester tester, {
    required Product Function() product,
    List<HealthCondition>? conditions,
    int household = 1,
    bool withProfile = true,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await db.close();
    });
    if (withProfile) {
      await db
          .into(db.healthProfile)
          .insert(
            HealthProfileCompanion.insert(
              birthYear: DateTime.now().year - 30,
              sex: Sex.male,
              heightCm: 170,
              weightKg: 70,
              activityLevel: ActivityLevel.sedentary,
              householdSize: Value(household),
              conditions: Value(conditions ?? const []),
            ),
          );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          remindersProvider.overrideWithValue(FakeReminders()),
        ],
        child: MaterialApp(
          home: Scaffold(body: ProductDetailsView(product: product())),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Sedentary 30-year-old man, 170 cm, 70 kg: about 1941 kcal, so the
  // sugar limit is about 48.5 g.
  Product snack({double pack = 400, double sugars = 12}) => Product(
    id: 'p1',
    updatedAt: DateTime.utc(2026),
    name: 'Choco cookies',
    category: ProductCategory.sweets,
    source: ProductSource.custom,
    packSizeG: pack,
    sugars100g: sugars,
    fat100g: 2,
    satFat100g: 1,
    salt100g: 0.2,
  );

  testWidgets('a big pack shows the warning banner with the disclaimer', (
    tester,
  ) async {
    // 400 g × 12 g = 48 g sugar ≈ 99% of the limit.
    await pumpDetails(tester, product: snack);
    expect(find.text('Think before you buy'), findsOneWidget);
    expect(find.textContaining('of your daily sugar limit'), findsOneWidget);
    expect(
      find.text('General information, not medical advice.'),
      findsOneWidget,
    );
  });

  testWidgets('shared by the household: no banner for the same pack', (
    tester,
  ) async {
    // 48 g ÷ 4 people = 12 g each ≈ 25%.
    await pumpDetails(tester, product: snack, household: 4);
    expect(find.text('Think before you buy'), findsNothing);
    expect(find.text('One pack shared by 4 people'), findsOneWidget);
  });

  testWidgets('High sugar + diabetes warns even for a small pack', (
    tester,
  ) async {
    await pumpDetails(
      tester,
      product: () => snack(pack: 20, sugars: 30),
      conditions: [HealthCondition.diabetes],
    );
    expect(find.text('Think before you buy'), findsOneWidget);
    expect(find.textContaining('which matters with diabetes'), findsOneWidget);
  });

  testWidgets('no profile: traffic lights and a prompt, no banner', (
    tester,
  ) async {
    await pumpDetails(tester, product: snack, withProfile: false);
    expect(find.text('Think before you buy'), findsNothing);
    expect(find.text('Set up profile'), findsOneWidget);
    expect(find.text('Traffic lights (per 100 g)'), findsOneWidget);
  });
}
