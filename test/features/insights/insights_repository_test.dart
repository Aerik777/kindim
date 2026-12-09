import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/core/nutrition/nutrition_rules.dart';
import 'package:kindim/features/insights/insights_repository.dart';

void main() {
  late AppDatabase db;
  late InsightsRepository repo;
  var notif = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = InsightsRepository(db);
    notif = 0;
  });
  tearDown(() => db.close());

  Future<void> buy({
    required DateTime at,
    ProductCategory category = ProductCategory.snacks,
    int quantity = 1,
    double? price,
    double? sugars,
    double? salt,
    double? fat,
    double? protein,
    double? carbs,
    double? energy,
    DateTime? deletedAt,
  }) => db
      .into(db.purchases)
      .insert(
        PurchasesCompanion.insert(
          productName: 'Item',
          category: category,
          purchasedAt: at,
          quantity: Value(quantity),
          priceNpr: Value(price),
          sugars: Value(sugars),
          salt: Value(salt),
          fat: Value(fat),
          protein: Value(protein),
          carbs: Value(carbs),
          energyKcal: Value(energy),
          deletedAt: Value(deletedAt),
          notifId: ++notif,
        ),
      );

  final start = DateTime.utc(2026, 12, 6);
  final end = DateTime.utc(2026, 12, 13);
  DateTime day(int d, [int h = 10]) => DateTime.utc(2026, 12, d, h);

  test('nutrition totals multiply by quantity and skip unknowns', () async {
    await buy(at: day(7), quantity: 2, sugars: 10, salt: 1, carbs: 50);
    await buy(at: day(8), sugars: 5, protein: 3);
    await buy(at: day(9)); // no nutrition at all

    final t = await repo.nutritionBetween(start, end);
    expect(t.items, 3);
    expect(t[Nutrient.sugars], 25); // 2×10 + 5
    expect(t[Nutrient.salt], 2);
    expect(t[Nutrient.protein], 3);
    expect(t.carbsG, 100);
    expect(t.missing[Nutrient.sugars], 1);
    expect(t.missing[Nutrient.salt], 2);
    expect(t.itemsWithoutNutrition, 1);
  });

  test('only purchases inside the period, never deleted ones', () async {
    await buy(at: start.subtract(const Duration(seconds: 1)), sugars: 100);
    await buy(at: start, sugars: 1); // start is included
    await buy(at: end.subtract(const Duration(milliseconds: 1)), sugars: 2);
    await buy(at: end, sugars: 100); // end is excluded
    await buy(at: day(8), sugars: 100, deletedAt: day(9));

    final t = await repo.nutritionBetween(start, end);
    expect(t.items, 2);
    expect(t[Nutrient.sugars], 3);
  });

  test('works with local-time period bounds', () async {
    await buy(at: day(7), sugars: 4);
    final t = await repo.nutritionBetween(start.toLocal(), end.toLocal());
    expect(t[Nutrient.sugars], 4);
  });

  test('an empty period is all zeros', () async {
    final t = await repo.nutritionBetween(start, end);
    expect(t.items, 0);
    expect(t[Nutrient.sugars], 0);
  });

  test('spending by category, highest first, price not × quantity', () async {
    await buy(
      at: day(7),
      quantity: 3,
      price: 150,
      category: ProductCategory.snacks,
    );
    await buy(at: day(8), price: 400, category: ProductCategory.dairy);
    await buy(at: day(8), price: 50, category: ProductCategory.snacks);
    await buy(at: day(9), category: ProductCategory.snacks); // no price
    await buy(at: day(9), price: 999, deletedAt: day(10));

    final s = await repo.spendingBetween(start, end);
    expect(s.byCategory.map((c) => (c.category, c.totalNpr, c.items)), [
      (ProductCategory.dairy, 400.0, 1),
      (ProductCategory.snacks, 200.0, 3),
    ]);
    expect(s.total, 600);
    expect(s.itemsWithoutPrice, 1);
  });

  test('energy split uses 4/4/9 kcal per gram', () async {
    await buy(at: day(7), carbs: 10, protein: 5, fat: 2);
    final split = energySplit(await repo.nutritionBetween(start, end));
    expect(split.carbs, 40);
    expect(split.protein, 20);
    expect(split.fat, 18);
  });

  test('per-person daily average', () {
    expect(perPersonDaily(140, household: 2, days: 7), 10);
  });
}
