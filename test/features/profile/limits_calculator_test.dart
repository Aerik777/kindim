import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/core/nutrition/nutrition_rules.dart';
import 'package:kindim/features/profile/limits_calculator.dart';

HealthProfileData profile({
  Sex sex = Sex.male,
  int birthYear = 1996, // 30 in 2026
  double heightCm = 170,
  double weightKg = 70,
  ActivityLevel activity = ActivityLevel.sedentary,
  List<HealthCondition> conditions = const [],
  int household = 1,
}) => HealthProfileData(
  id: 'p',
  updatedAt: DateTime.utc(2026),
  birthYear: birthYear,
  sex: sex,
  heightCm: heightCm,
  weightKg: weightKg,
  activityLevel: activity,
  householdSize: household,
  conditions: conditions,
);

void main() {
  const calc = LimitsCalculator();
  DailyLimits limits(HealthProfileData p) =>
      calc.calculate(p, currentYear: 2026);

  group('BMR (Mifflin-St Jeor)', () {
    // 10×70 + 6.25×170 − 5×30 = 1612.5
    test('male +5', () {
      expect(
        calc.bmr(sex: Sex.male, weightKg: 70, heightCm: 170, age: 30),
        1617.5,
      );
    });
    test('female −161', () {
      expect(
        calc.bmr(sex: Sex.female, weightKg: 70, heightCm: 170, age: 30),
        1451.5,
      );
    });
    test('other is the average of the two', () {
      expect(
        calc.bmr(sex: Sex.other, weightKg: 70, heightCm: 170, age: 30),
        (1617.5 + 1451.5) / 2,
      );
    });
  });

  test('energy uses the activity factor', () {
    for (final a in ActivityLevel.values) {
      expect(
        limits(profile(activity: a))[Nutrient.energy],
        closeTo(1617.5 * activityFactors[a]!, 1e-9),
      );
    }
  });

  group('no conditions (WHO defaults)', () {
    final l = limits(profile());
    final kcal = 1617.5 * 1.2; // 1941

    test('sugar 10% of energy', () {
      expect(l[Nutrient.sugars], closeTo(kcal * 0.10 / 4, 1e-9));
    });
    test('salt 5 g', () => expect(l[Nutrient.salt], 5));
    test('fat 30% of energy', () {
      expect(l[Nutrient.fat], closeTo(kcal * 0.30 / 9, 1e-9));
    });
    test('sat fat 10% of energy', () {
      expect(l[Nutrient.satFat], closeTo(kcal * 0.10 / 9, 1e-9));
    });
    test('protein 0.83 g/kg', () {
      expect(l[Nutrient.protein], closeTo(0.83 * 70, 1e-9));
    });
    test('fibre 25 g', () => expect(l[Nutrient.fiber], 25));
  });

  group('conditions make limits stricter', () {
    final base = limits(profile());
    final kcal = base[Nutrient.energy];

    test('diabetes: sugar 5%', () {
      final l = limits(profile(conditions: [HealthCondition.diabetes]));
      expect(l[Nutrient.sugars], closeTo(kcal * 0.05 / 4, 1e-9));
      expect(l[Nutrient.salt], 5);
      expect(l[Nutrient.satFat], base[Nutrient.satFat]);
    });

    test('hypertension: salt 3.75 g', () {
      final l = limits(profile(conditions: [HealthCondition.hypertension]));
      expect(l[Nutrient.salt], 3.75);
      expect(l[Nutrient.sugars], base[Nutrient.sugars]);
    });

    test('high cholesterol: sat fat 6%', () {
      final l = limits(profile(conditions: [HealthCondition.highCholesterol]));
      expect(l[Nutrient.satFat], closeTo(kcal * 0.06 / 9, 1e-9));
      expect(l[Nutrient.salt], 5);
    });

    test('heart disease: salt 3.75 g and sat fat 6%', () {
      final l = limits(profile(conditions: [HealthCondition.heartDisease]));
      expect(l[Nutrient.salt], 3.75);
      expect(l[Nutrient.satFat], closeTo(kcal * 0.06 / 9, 1e-9));
      expect(l[Nutrient.sugars], base[Nutrient.sugars]);
    });

    test('every combination applies each rule independently', () {
      final all = HealthCondition.values;
      for (var mask = 0; mask < 1 << all.length; mask++) {
        final cs = [
          for (var i = 0; i < all.length; i++)
            if (mask & (1 << i) != 0) all[i],
        ];
        final l = limits(profile(conditions: cs));
        final diabetes = cs.contains(HealthCondition.diabetes);
        final heart = cs.contains(HealthCondition.heartDisease);
        final bp = cs.contains(HealthCondition.hypertension);
        final chol = cs.contains(HealthCondition.highCholesterol);

        expect(
          l[Nutrient.sugars],
          closeTo(kcal * (diabetes ? 0.05 : 0.10) / 4, 1e-9),
          reason: '$cs',
        );
        expect(l[Nutrient.salt], bp || heart ? 3.75 : 5, reason: '$cs');
        expect(
          l[Nutrient.satFat],
          closeTo(kcal * (chol || heart ? 0.06 : 0.10) / 9, 1e-9),
          reason: '$cs',
        );
        expect(l[Nutrient.fat], base[Nutrient.fat], reason: '$cs');
      }
    });
  });
}
