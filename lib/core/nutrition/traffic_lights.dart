/// Front-of-pack traffic lights per 100 g (plans.md §8.5).
///
/// Source: UK Food Standards Agency, "Guide to creating a front of pack
/// nutrition label for pre-packed products sold through retail outlets".
library;

enum TrafficLight { low, medium, high }

enum LimitedNutrient { sugars, fat, satFat, salt }

/// Upper bounds per 100 g: `<= low` is Low, `<= medium` is Medium, above is High.
const _thresholds = <LimitedNutrient, ({double low, double medium})>{
  LimitedNutrient.sugars: (low: 5, medium: 22.5),
  LimitedNutrient.fat: (low: 3, medium: 17.5),
  LimitedNutrient.satFat: (low: 1.5, medium: 5),
  LimitedNutrient.salt: (low: 0.3, medium: 1.5),
};

/// The light for [gramsPer100g] of [nutrient], or null if the amount is unknown.
TrafficLight? trafficLight(LimitedNutrient nutrient, double? gramsPer100g) {
  if (gramsPer100g == null) return null;
  final t = _thresholds[nutrient]!;
  if (gramsPer100g <= t.low) return TrafficLight.low;
  if (gramsPer100g <= t.medium) return TrafficLight.medium;
  return TrafficLight.high;
}
