/// Every daily limit the app uses, with its source (plans.md §8.5).
///
/// Change a number here and the limits, warnings, insights and tips all
/// follow. These are general guidelines for adults, not medical advice.
library;

import '../db/enums.dart';

/// Energy per gram of each macronutrient (Atwater factors).
const kcalPerGramCarbs = 4.0;
const kcalPerGramProtein = 4.0;
const kcalPerGramFat = 9.0;
const kcalPerGramSugar = 4.0;

/// Activity factors for BMR × factor (Mifflin-St Jeor energy estimate).
const activityFactors = {
  ActivityLevel.sedentary: 1.2,
  ActivityLevel.light: 1.375,
  ActivityLevel.moderate: 1.55,
  ActivityLevel.active: 1.725,
};

/// Free sugars: at most 10% of energy, 5% with diabetes.
/// Source: WHO, "Guideline: Sugars intake for adults and children" (2015).
/// OFF lists total sugars, so using them is a cautious approximation.
const sugarEnergyShare = 0.10;
const sugarEnergyShareDiabetes = 0.05;

/// Salt: 5 g a day; 3.75 g (1,500 mg sodium) with hypertension or heart
/// disease. Sources: WHO, "Guideline: Sodium intake for adults and children"
/// (2012); American Heart Association sodium recommendation.
const saltGrams = 5.0;
const saltGramsStrict = 3.75;

/// Total fat: at most 30% of energy.
/// Source: WHO, "Healthy diet" fact sheet / Guideline on fat intake (2023).
const fatEnergyShare = 0.30;

/// Saturated fat: at most 10% of energy; 6% with high cholesterol or heart
/// disease. Sources: WHO (2023); American Heart Association.
const satFatEnergyShare = 0.10;
const satFatEnergyShareStrict = 0.06;

/// Protein minimum: 0.83 g per kg of body weight.
/// Source: ICMR-NIN, "Nutrient Requirements for Indians" (2020).
const proteinGramsPerKg = 0.83;

/// Fibre minimum: 25 g a day.
/// Source: WHO, "Carbohydrate intake for adults and children" (2023).
const fiberGrams = 25.0;

/// A scan-time warning shows when one pack uses this share of a person's
/// daily limit (plans.md §8.5 step 2).
const packWarningShare = 0.5;

/// Insights limit bars: green under 80%, amber 80–100%, red above (§8.6).
const limitAmberFrom = 0.8;

/// Conditions that make a nutrient matter more (traffic light 🔴 + this
/// condition triggers the warning banner).
const conditionNutrients = {
  HealthCondition.diabetes: {Nutrient.sugars},
  HealthCondition.hypertension: {Nutrient.salt},
  HealthCondition.highCholesterol: {Nutrient.satFat},
  HealthCondition.heartDisease: {Nutrient.salt, Nutrient.satFat},
};

/// Nutrients the app tracks against a daily value.
enum Nutrient {
  energy,
  sugars,
  fat,
  satFat,
  salt,
  protein,
  fiber;

  /// Protein and fibre are minimum targets; the rest are upper limits.
  bool get isTarget => this == protein || this == fiber;

  String get label => switch (this) {
    energy => 'Energy',
    sugars => 'Sugar',
    fat => 'Fat',
    satFat => 'Saturated fat',
    salt => 'Salt',
    protein => 'Protein',
    fiber => 'Fibre',
  };

  String get unit => this == energy ? 'kcal' : 'g';
}

/// The limits that can trigger warnings (plans.md §8.5).
const limitedNutrients = [
  Nutrient.sugars,
  Nutrient.salt,
  Nutrient.fat,
  Nutrient.satFat,
];
