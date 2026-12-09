import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/nutrition/nutrition_rules.dart';

/// A person's daily values (plans.md §8.5). Protein and fibre are minimum
/// targets; the rest are upper limits.
class DailyLimits {
  const DailyLimits(this.values);

  final Map<Nutrient, double> values;

  double operator [](Nutrient n) => values[n]!;
}

/// Works out daily limits from the profile using [nutrition_rules.dart].
class LimitsCalculator {
  const LimitsCalculator();

  /// Basal metabolic rate, Mifflin-St Jeor. "Other" uses the average of the
  /// male and female formulas (plans.md §7).
  double bmr({
    required Sex sex,
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    return switch (sex) {
      Sex.male => base + 5,
      Sex.female => base - 161,
      Sex.other => base - 78,
    };
  }

  DailyLimits calculate(HealthProfileData p, {required int currentYear}) {
    final age = currentYear - p.birthYear;
    final energy =
        bmr(sex: p.sex, weightKg: p.weightKg, heightCm: p.heightCm, age: age) *
        activityFactors[p.activityLevel]!;
    final c = p.conditions.toSet();
    final heart = c.contains(HealthCondition.heartDisease);

    final sugarShare = c.contains(HealthCondition.diabetes)
        ? sugarEnergyShareDiabetes
        : sugarEnergyShare;
    final salt = c.contains(HealthCondition.hypertension) || heart
        ? saltGramsStrict
        : saltGrams;
    final satShare = c.contains(HealthCondition.highCholesterol) || heart
        ? satFatEnergyShareStrict
        : satFatEnergyShare;

    return DailyLimits({
      Nutrient.energy: energy,
      Nutrient.sugars: energy * sugarShare / kcalPerGramSugar,
      Nutrient.fat: energy * fatEnergyShare / kcalPerGramFat,
      Nutrient.satFat: energy * satShare / kcalPerGramFat,
      Nutrient.salt: salt,
      Nutrient.protein: proteinGramsPerKg * p.weightKg,
      Nutrient.fiber: fiberGrams,
    });
  }
}
