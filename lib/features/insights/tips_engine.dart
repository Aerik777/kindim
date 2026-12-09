/// Rule-based health tips (plans.md §8.7). Pure logic, no Flutter.
library;

import '../../core/db/enums.dart';
import '../../core/nutrition/nutrition_rules.dart';
import '../profile/limits_calculator.dart';

/// What the tips look at: per-person daily averages for a period.
class TipInput {
  const TipInput({
    required this.averages,
    required this.limits,
    required this.conditions,
    required this.hasData,
  });

  /// Per-person daily average per nutrient. Missing = unknown.
  final Map<Nutrient, double> averages;
  final DailyLimits limits;
  final List<HealthCondition> conditions;

  /// For each nutrient, whether any purchase in the period had a value.
  /// Tips never fire on nutrients with no data.
  final Set<Nutrient> hasData;

  bool over(Nutrient n) =>
      hasData.contains(n) && (averages[n] ?? 0) > limits[n];
  bool under(Nutrient n) =>
      hasData.contains(n) && (averages[n] ?? 0) < limits[n];
  bool has(HealthCondition c) => conditions.contains(c);
}

class TipRule {
  const TipRule({
    required this.id,
    required this.when,
    required this.text,
    required this.source,
  });

  final String id;
  final bool Function(TipInput) when;
  final String text;
  final String source;
}

/// The rules table. Order = display order; more specific tips come first.
final tipRules = <TipRule>[
  TipRule(
    id: 'sugar_diabetes',
    when: (i) => i.over(Nutrient.sugars) && i.has(HealthCondition.diabetes),
    text:
        'High sugar matters more with diabetes. Check with your doctor about '
        'safe amounts.',
    source: 'WHO sugars guideline (2015)',
  ),
  TipRule(
    id: 'sugar',
    when: (i) => i.over(Nutrient.sugars),
    text:
        'Your sugar is above your limit. Try swapping sweetened drinks for '
        'water or plain tea.',
    source: 'WHO sugars guideline (2015)',
  ),
  TipRule(
    id: 'salt_bp',
    when: (i) =>
        i.over(Nutrient.salt) &&
        (i.has(HealthCondition.hypertension) ||
            i.has(HealthCondition.heartDisease)),
    text:
        'Too much salt raises blood pressure. Taste food before adding salt, '
        'and limit pickles (achar) and packaged snacks.',
    source: 'AHA sodium recommendation',
  ),
  TipRule(
    id: 'salt',
    when: (i) => i.over(Nutrient.salt),
    text:
        'Instant noodles and namkeen are often high in salt. Try having them '
        'less often.',
    source: 'WHO sodium guideline (2012)',
  ),
  TipRule(
    id: 'satfat_cholesterol',
    when: (i) =>
        i.over(Nutrient.satFat) &&
        (i.has(HealthCondition.highCholesterol) ||
            i.has(HealthCondition.heartDisease)),
    text:
        'Choose oils low in saturated fat, such as mustard or sunflower oil, '
        'over ghee or vanaspati.',
    source: 'AHA saturated fat recommendation',
  ),
  TipRule(
    id: 'satfat',
    when: (i) => i.over(Nutrient.satFat),
    text:
        'Your saturated fat is above your limit. Fried snacks, biscuits and '
        'ghee are common sources.',
    source: 'WHO fat guideline (2023)',
  ),
  TipRule(
    id: 'fat',
    when: (i) => i.over(Nutrient.fat),
    text:
        'Your fat is above your limit. Try boiled, steamed or roasted food '
        'instead of fried.',
    source: 'WHO fat guideline (2023)',
  ),
  TipRule(
    id: 'fiber',
    when: (i) => i.under(Nutrient.fiber),
    text: 'Add more vegetables, dal and whole grains.',
    source: 'WHO carbohydrate guideline (2023)',
  ),
];

/// The tips that apply, in table order.
List<TipRule> tipsFor(TipInput input) => [
  for (final r in tipRules)
    if (r.when(input)) r,
];

/// Every tips screen shows this (plans.md §8.7).
const tipsDisclaimer =
    'General information, not medical advice. Consult a health professional.';
