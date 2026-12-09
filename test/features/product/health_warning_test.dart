import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/core/nutrition/nutrition_rules.dart';
import 'package:kindim/features/product/health_warning.dart';
import 'package:kindim/features/profile/limits_calculator.dart';

Product product({
  double? packSizeG = 100,
  double? sugars = 10,
  double? fat = 5,
  double? satFat = 1,
  double? salt = 0.5,
}) => Product(
  id: 'x',
  updatedAt: DateTime.utc(2026),
  name: 'Test',
  category: ProductCategory.snacks,
  source: ProductSource.custom,
  packSizeG: packSizeG,
  sugars100g: sugars,
  fat100g: fat,
  satFat100g: satFat,
  salt100g: salt,
);

void main() {
  // Round numbers to keep the maths readable.
  const limits = DailyLimits({
    Nutrient.energy: 2000,
    Nutrient.sugars: 50,
    Nutrient.fat: 66,
    Nutrient.satFat: 22,
    Nutrient.salt: 5,
    Nutrient.protein: 58,
    Nutrient.fiber: 25,
  });

  HealthWarning eval(
    Product p, {
    int household = 1,
    List<HealthCondition> conditions = const [],
    Map<Nutrient, double>? week,
  }) => evaluateWarning(
    product: p,
    limits: limits,
    householdSize: household,
    conditions: conditions,
    weekTotals: week,
  );

  test('pack share of the daily limit', () {
    // 450 g pack × 10 g/100 g = 45 g sugar = 90% of 50 g.
    final w = eval(product(packSizeG: 450));
    final sugar = w.shares.firstWhere((s) => s.nutrient == Nutrient.sugars);
    expect(sugar.packGrams, 45);
    expect(sugar.percent, 90);
    expect(w.showBanner, isTrue);
    expect(w.reasons.first, 'One pack is 90% of your daily sugar limit.');
  });

  test('household size divides the pack per person', () {
    // Same 45 g shared by 3 = 15 g each = 30%.
    final w = eval(product(packSizeG: 450), household: 3);
    final sugar = w.shares.firstWhere((s) => s.nutrient == Nutrient.sugars);
    expect(sugar.perPerson, 15);
    expect(sugar.percent, 30);
    expect(w.reasons, isEmpty);
    expect(w.showBanner, isFalse);
  });

  test('banner at exactly 50%, shared wording for households', () {
    // 500 g × 10 g = 50 g ÷ 2 = 25 g = 50%.
    final w = eval(product(packSizeG: 500), household: 2);
    expect(
      w.reasons.single,
      "Shared between 2 people, one pack is 50% of each person's daily "
      'sugar limit.',
    );
  });

  test(
    'High light + related condition shows the banner even for a small pack',
    () {
      // 30 g sugar /100 g is High; a 20 g pack is only 6 g = 12%.
      final w = eval(
        product(packSizeG: 20, sugars: 30),
        conditions: [HealthCondition.diabetes],
      );
      expect(w.reasons, ['High in sugar, which matters with diabetes.']);
    },
  );

  test('High light without the related condition does not warn', () {
    final w = eval(
      product(packSizeG: 20, sugars: 30),
      conditions: [HealthCondition.hypertension],
    );
    expect(w.showBanner, isFalse);
  });

  test('heart disease relates to both salt and saturated fat', () {
    final w = eval(
      product(packSizeG: 10, salt: 2, satFat: 6),
      conditions: [HealthCondition.heartDisease],
    );
    expect(w.reasons, [
      'High in salt, which matters with heart disease.',
      'High in saturated fat, which matters with heart disease.',
    ]);
  });

  test('unknown pack size: no shares, but condition warnings still work', () {
    final w = eval(
      product(packSizeG: null, sugars: 30),
      conditions: [HealthCondition.diabetes],
    );
    expect(w.shares, isEmpty);
    expect(w.reasons, hasLength(1));
  });

  test('unknown nutrients are left out', () {
    final w = eval(product(sugars: null, salt: null));
    expect(w.shares.map((s) => s.nutrient), [Nutrient.fat, Nutrient.satFat]);
  });

  group('weekly check', () {
    // Weekly limit per person = 50 g × 7 = 350 g sugar.
    test('warns when this pack crosses the weekly limit', () {
      final w = eval(product(), week: {Nutrient.sugars: 345});
      expect(w.weekly, [
        'Buying this puts your weekly sugar above your limit.',
      ]);
    });

    test('says when the week is already over', () {
      final w = eval(product(), week: {Nutrient.sugars: 400});
      expect(w.weekly, ['Your sugar this week is already above your limit.']);
    });

    test('quiet when still under', () {
      final w = eval(product(), week: {Nutrient.sugars: 100});
      expect(w.weekly, isEmpty);
    });

    test('divides the week by household size', () {
      // 345 + 10 = 355 g ÷ 2 people ÷ 7 = 25 g/day, under 50.
      final w = eval(product(), household: 2, week: {Nutrient.sugars: 345});
      expect(w.weekly, isEmpty);
    });
  });
}
