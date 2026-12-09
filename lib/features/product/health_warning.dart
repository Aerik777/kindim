/// Scan-time health warning (plans.md §8.5, F4). Pure logic, no Flutter.
library;

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/nutrition/nutrition_rules.dart';
import '../../core/nutrition/traffic_lights.dart';
import '../profile/limits_calculator.dart';
import '../purchases/purchase_repository.dart';

/// How much of one person's daily limit a pack uses.
class PackShare {
  const PackShare(this.nutrient, this.packGrams, this.perPerson, this.limit);

  final Nutrient nutrient;
  final double packGrams;

  /// [packGrams] ÷ household size.
  final double perPerson;
  final double limit;

  double get share => perPerson / limit;
  int get percent => (share * 100).round();
}

class HealthWarning {
  const HealthWarning({
    required this.shares,
    required this.reasons,
    required this.weekly,
  });

  /// Per limited nutrient whose amount per pack is known.
  final List<PackShare> shares;

  /// Why the banner shows (step 2).
  final List<String> reasons;

  /// Weekly check messages (step 3).
  final List<String> weekly;

  bool get showBanner => reasons.isNotEmpty || weekly.isNotEmpty;
}

double? _per100g(Product p, Nutrient n) => switch (n) {
  Nutrient.sugars => p.sugars100g,
  Nutrient.fat => p.fat100g,
  Nutrient.satFat => p.satFat100g,
  Nutrient.salt => p.salt100g,
  Nutrient.energy => p.energyKcal100g,
  Nutrient.protein => p.protein100g,
  Nutrient.fiber => p.fiber100g,
};

LimitedNutrient? _light(Nutrient n) => switch (n) {
  Nutrient.sugars => LimitedNutrient.sugars,
  Nutrient.fat => LimitedNutrient.fat,
  Nutrient.satFat => LimitedNutrient.satFat,
  Nutrient.salt => LimitedNutrient.salt,
  _ => null,
};

String _lower(Nutrient n) => n.label.toLowerCase();

/// Works out the warning for one pack of [product].
///
/// [weekTotals] is what was already bought this week (all people), used for
/// the weekly check; pass null to skip it.
HealthWarning evaluateWarning({
  required Product product,
  required DailyLimits limits,
  required int householdSize,
  required List<HealthCondition> conditions,
  Map<Nutrient, double>? weekTotals,
}) {
  final household = householdSize < 1 ? 1 : householdSize;
  final shares = <PackShare>[];
  final reasons = <String>[];
  final weekly = <String>[];

  final related = {for (final c in conditions) ...?conditionNutrients[c]};

  for (final n in limitedNutrients) {
    final per100 = _per100g(product, n);
    final pack = perPack(per100, product.packSizeG);
    final limit = limits[n];

    if (pack != null) {
      final s = PackShare(n, pack, pack / household, limit);
      shares.add(s);
      if (s.share >= packWarningShare) {
        reasons.add(
          household == 1
              ? 'One pack is ${s.percent}% of your daily ${_lower(n)} limit.'
              : 'Shared between $household people, one pack is '
                    '${s.percent}% of each person\'s daily ${_lower(n)} limit.',
        );
      }

      // Weekly check: would this pack push this week's per-person daily
      // average over the limit?
      if (weekTotals != null) {
        final before = (weekTotals[n] ?? 0) / household / 7;
        final after = ((weekTotals[n] ?? 0) + pack) / household / 7;
        if (after > limit) {
          weekly.add(
            before > limit
                ? 'Your ${_lower(n)} this week is already above your limit.'
                : 'Buying this puts your weekly ${_lower(n)} above your limit.',
          );
        }
      }
    }

    // 🔴 High for a nutrient tied to one of the user's conditions.
    final lightNutrient = _light(n);
    if (related.contains(n) &&
        lightNutrient != null &&
        trafficLight(lightNutrient, per100) == TrafficLight.high) {
      final cs = conditions
          .where((c) => conditionNutrients[c]?.contains(n) ?? false)
          .map(_conditionName)
          .join(' and ');
      reasons.add('High in ${_lower(n)}, which matters with $cs.');
    }
  }

  return HealthWarning(shares: shares, reasons: reasons, weekly: weekly);
}

String _conditionName(HealthCondition c) => switch (c) {
  HealthCondition.diabetes => 'diabetes',
  HealthCondition.hypertension => 'high blood pressure',
  HealthCondition.highCholesterol => 'high cholesterol',
  HealthCondition.heartDisease => 'heart disease',
};
