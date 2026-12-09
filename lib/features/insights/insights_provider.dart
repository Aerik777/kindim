import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/nutrition/nutrition_rules.dart';
import '../profile/limits_calculator.dart';
import '../profile/profile_repository.dart';
import '../purchases/purchase_repository.dart';
import '../settings/settings_provider.dart';
import 'insights_repository.dart';
import 'period.dart';
import 'tips_engine.dart';

/// The period picked on the Insights tab.
class PeriodNotifier extends Notifier<Period> {
  @override
  Period build() => thisWeek(DateTime.now());

  void week() => state = thisWeek(DateTime.now());

  void month() =>
      state = thisMonth(DateTime.now(), ref.read(settingsProvider).dateDisplay);

  void custom(DateTime first, DateTime last) =>
      state = customPeriod(first, last, ref.read(settingsProvider).dateDisplay);
}

final periodProvider = NotifierProvider<PeriodNotifier, Period>(
  PeriodNotifier.new,
);

class InsightsData {
  const InsightsData({
    required this.period,
    required this.spending,
    required this.previousSpending,
    required this.nutrition,
    required this.household,
    required this.limits,
    required this.tips,
  });

  final Period period;
  final Spending spending;
  final Spending previousSpending;
  final NutritionTotals nutrition;
  final int household;

  /// Null without a health profile.
  final DailyLimits? limits;
  final List<TipRule> tips;

  /// Per-person daily average (plans.md §8.6 step 3).
  double average(Nutrient n) =>
      perPersonDaily(nutrition[n], household: household, days: period.days);

  /// Nutrients with a value from at least one purchase.
  Set<Nutrient> get withData => {
    for (final n in Nutrient.values)
      if (nutrition.items > (nutrition.missing[n] ?? 0)) n,
  };
}

final insightsProvider = FutureProvider.autoDispose<InsightsData>((ref) async {
  ref.watch(purchasesProvider); // refresh when purchases change
  final period = ref.watch(periodProvider);
  final profile = await ref.watch(profileProvider.future);
  final limits = ref.watch(dailyLimitsProvider);
  final repo = ref.watch(insightsRepositoryProvider);
  final previous = period.previous();

  final spending = await repo.spendingBetween(period.start, period.end);
  final previousSpending = await repo.spendingBetween(
    previous.start,
    previous.end,
  );
  final nutrition = await repo.nutritionBetween(period.start, period.end);

  final data = InsightsData(
    period: period,
    spending: spending,
    previousSpending: previousSpending,
    nutrition: nutrition,
    household: profile?.householdSize ?? 1,
    limits: limits,
    tips: const [],
  );
  if (limits == null || nutrition.items == 0) return data;

  final tips = tipsFor(
    TipInput(
      averages: {for (final n in Nutrient.values) n: data.average(n)},
      limits: limits,
      conditions: profile?.conditions ?? const [],
      hasData: data.withData,
    ),
  );
  return InsightsData(
    period: period,
    spending: spending,
    previousSpending: previousSpending,
    nutrition: nutrition,
    household: data.household,
    limits: limits,
    tips: tips,
  );
});
