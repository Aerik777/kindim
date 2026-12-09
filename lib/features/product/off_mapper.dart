import 'package:drift/drift.dart';
import 'package:openfoodfacts/openfoodfacts.dart' as off;

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import 'category_mapper.dart';

/// Converts an Open Food Facts product into a row for the products table.
ProductsCompanion productFromOff(
  off.Product p, {
  required String barcode,
  required DateTime now,
}) {
  final nutrients = _per100gAsSold(p.nutrition);
  double? value(String offTag) => _grams(nutrients?[offTag]);

  final name = p.productName?.trim();
  final brand = p.brands?.split(',').first.trim();

  return ProductsCompanion(
    barcode: Value(barcode),
    name: Value(name == null || name.isEmpty ? 'Unknown product' : name),
    brand: Value(brand == null || brand.isEmpty ? null : brand),
    imageUrl: Value(p.imageFrontUrl),
    category: Value(mapOffCategory(p.categoriesTags)),
    // Grams, or millilitres for drinks (treated the same for per-pack maths).
    packSizeG: Value(p.packagingQuantity),
    energyKcal100g: Value(value('energy-kcal')),
    sugars100g: Value(value('sugars')),
    fat100g: Value(value('fat')),
    satFat100g: Value(value('saturated-fat')),
    salt100g: Value(value('salt')),
    protein100g: Value(value('proteins')),
    carbs100g: Value(value('carbohydrates')),
    fiber100g: Value(value('fiber')),
    source: const Value(ProductSource.off),
    fetchedAt: Value(now),
    updatedAt: Value(now),
    deletedAt: const Value(null),
  );
}

/// Nutrients per 100 g as sold, from the API v3.5 `nutrition` object.
///
/// Prefers OFF's `aggregated_set` (its best combined values), falling back to
/// the first matching `input_sets` entry.
Map<String, dynamic>? _per100gAsSold(Map<String, dynamic>? nutrition) {
  if (nutrition == null) return null;

  bool matches(Object? set) =>
      set is Map &&
      set['per'] == '100g' &&
      (set['preparation'] ?? 'as_sold') == 'as_sold' &&
      set['nutrients'] is Map;

  final aggregated = nutrition['aggregated_set'];
  if (matches(aggregated)) {
    return Map<String, dynamic>.from(aggregated['nutrients'] as Map);
  }
  final inputs = nutrition['input_sets'];
  if (inputs is List) {
    for (final set in inputs) {
      if (matches(set)) {
        return Map<String, dynamic>.from((set as Map)['nutrients'] as Map);
      }
    }
  }
  return null;
}

/// A nutrient value in grams (or kcal for energy), converting mg and µg.
double? _grams(Object? nutrient) {
  if (nutrient is! Map) return null;
  final raw = nutrient['value'] ?? nutrient['value_computed'];
  if (raw is! num) return null;
  return switch (nutrient['unit']) {
    'mg' => raw / 1000,
    'µg' || 'mcg' => raw / 1000000,
    _ => raw.toDouble(),
  };
}
