import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/db/enums.dart';
import '../../core/nutrition/nutrition_rules.dart';

/// Nutrition bought in a period: per-pack amounts × quantity, summed.
/// Purchases with an unknown value are left out of that nutrient's total
/// (plans.md §8.6 step 4).
class NutritionTotals {
  const NutritionTotals({
    required this.items,
    required this.totals,
    required this.missing,
    required this.carbsG,
    required this.itemsWithoutNutrition,
  });

  /// Purchases in the period.
  final int items;

  /// Total per nutrient, in grams (kcal for energy).
  final Map<Nutrient, double> totals;

  /// How many purchases had no value for each nutrient.
  final Map<Nutrient, int> missing;

  final double carbsG;

  /// Purchases with no nutrition data at all.
  final int itemsWithoutNutrition;

  double operator [](Nutrient n) => totals[n] ?? 0;
}

class CategorySpend {
  const CategorySpend(this.category, this.totalNpr, this.items);

  final ProductCategory category;
  final double totalNpr;
  final int items;
}

class Spending {
  const Spending(this.byCategory, this.itemsWithoutPrice);

  /// Highest spend first.
  final List<CategorySpend> byCategory;
  final int itemsWithoutPrice;

  double get total => byCategory.fold(0, (sum, c) => sum + c.totalNpr);
}

/// SQL aggregation for Insights and the weekly check (plans.md §8.5, §8.6).
/// Deleted purchases are always skipped.
class InsightsRepository {
  InsightsRepository(this._db);

  final AppDatabase _db;

  $PurchasesTable get _p => _db.purchases;

  Expression<bool> _inPeriod(DateTime start, DateTime end) =>
      _p.deletedAt.isNull() &
      _p.purchasedAt.isBiggerOrEqualValue(start.toUtc()) &
      _p.purchasedAt.isSmallerThanValue(end.toUtc());

  Map<Nutrient, GeneratedColumn<double>> get _columns => {
    Nutrient.energy: _p.energyKcal,
    Nutrient.sugars: _p.sugars,
    Nutrient.fat: _p.fat,
    Nutrient.satFat: _p.satFat,
    Nutrient.salt: _p.salt,
    Nutrient.protein: _p.protein,
    Nutrient.fiber: _p.fiber,
  };

  /// [start] inclusive, [end] exclusive.
  Future<NutritionTotals> nutritionBetween(DateTime start, DateTime end) async {
    final qty = _p.quantity.cast<double>();
    Expression<double> sumOf(GeneratedColumn<double> c) => (c * qty).sum();

    final sums = {for (final e in _columns.entries) e.key: sumOf(e.value)};
    final missing = {
      for (final e in _columns.entries)
        e.key: _p.id.count(filter: e.value.isNull()),
    };
    final carbs = sumOf(_p.carbs);
    final items = _p.id.count();
    final noData = _p.id.count(
      filter: [
        ..._columns.values,
        _p.carbs,
      ].map((c) => c.isNull()).reduce((a, b) => a & b),
    );

    final row =
        await (_db.selectOnly(_p)
              ..addColumns([
                ...sums.values,
                ...missing.values,
                carbs,
                items,
                noData,
              ])
              ..where(_inPeriod(start, end)))
            .getSingle();

    return NutritionTotals(
      items: row.read(items) ?? 0,
      totals: {for (final e in sums.entries) e.key: row.read(e.value) ?? 0},
      missing: {for (final e in missing.entries) e.key: row.read(e.value) ?? 0},
      carbsG: row.read(carbs) ?? 0,
      itemsWithoutNutrition: row.read(noData) ?? 0,
    );
  }

  /// Spending by category (price is the total paid, so not × quantity).
  Future<Spending> spendingBetween(DateTime start, DateTime end) async {
    final total = _p.priceNpr.sum();
    final items = _p.id.count();
    final noPrice = _p.id.count(filter: _p.priceNpr.isNull());
    final rows =
        await (_db.selectOnly(_p)
              ..addColumns([_p.category, total, items, noPrice])
              ..where(_inPeriod(start, end))
              ..groupBy([_p.category]))
            .get();

    final byCategory = [
      for (final r in rows)
        CategorySpend(
          r.readWithConverter<ProductCategory?, String>(_p.category)!,
          r.read(total) ?? 0,
          r.read(items) ?? 0,
        ),
    ]..sort((a, b) => b.totalNpr.compareTo(a.totalNpr));
    final withoutPrice = rows.fold(0, (n, r) => n + (r.read(noPrice) ?? 0));
    return Spending(byCategory, withoutPrice);
  }
}

final insightsRepositoryProvider = Provider<InsightsRepository>(
  (ref) => InsightsRepository(ref.watch(databaseProvider)),
);

/// kcal from carbohydrate, protein and fat (plans.md §8.6 step 2).
({double carbs, double protein, double fat}) energySplit(NutritionTotals t) => (
  carbs: t.carbsG * kcalPerGramCarbs,
  protein: t[Nutrient.protein] * kcalPerGramProtein,
  fat: t[Nutrient.fat] * kcalPerGramFat,
);

/// Per-person daily average = total ÷ household size ÷ days (§8.6 step 3).
double perPersonDaily(
  double total, {
  required int household,
  required int days,
}) => total / household / days;
