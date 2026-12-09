import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/enums.dart';
import '../../core/nutrition/nutrition_rules.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../product/category_labels.dart';
import 'insights_provider.dart';
import 'insights_repository.dart';
import 'period.dart';
import 'tips_engine.dart';

/// The Insights tab (plans.md §8.6, §8.7): period selector, spending chart,
/// nutrition pie chart, limit bars and tips.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(periodProvider);
    final insights = ref.watch(insightsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _PeriodSelector(period: period),
          const SizedBox(height: 4),
          Text(period.label, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          switch (insights) {
            AsyncData(:final value) when value.nutrition.items == 0 =>
              const _EmptyPeriod(),
            AsyncData(:final value) => _InsightsBody(data: value),
            AsyncError() => const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                "Couldn't load insights.",
                textAlign: TextAlign.center,
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector({required this.period});

  final Period period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(periodProvider.notifier);
    return SegmentedButton<PeriodKind>(
      segments: const [
        ButtonSegment(value: PeriodKind.week, label: Text('This week')),
        ButtonSegment(value: PeriodKind.month, label: Text('This month')),
        ButtonSegment(value: PeriodKind.custom, label: Text('Custom')),
      ],
      selected: {period.kind},
      showSelectedIcon: false,
      onSelectionChanged: (s) async {
        switch (s.first) {
          case PeriodKind.week:
            notifier.week();
          case PeriodKind.month:
            notifier.month();
          case PeriodKind.custom:
            final now = DateTime.now();
            final range = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2015),
              lastDate: DateTime(now.year, now.month, now.day),
              initialDateRange: DateTimeRange(
                start: period.start,
                end: period.end.subtract(const Duration(days: 1)),
              ),
            );
            if (range != null) notifier.custom(range.start, range.end);
        }
      },
    );
  }
}

class _EmptyPeriod extends StatelessWidget {
  const _EmptyPeriod();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.insights_outlined, size: 56, color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            'No purchases in this period.\nAdd purchases to see your '
            'spending and nutrition.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({required this.data});

  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          title: 'Spending',
          child: _SpendingCard(data: data),
        ),
        _Section(
          title: 'Where your energy comes from',
          child: _EnergyPie(data: data),
        ),
        _Section(
          title: 'Daily average per person vs your limits',
          child: _LimitBars(data: data),
        ),
        if (data.limits != null)
          _Section(
            title: 'Tips',
            child: _Tips(tips: data.tips),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

String _rs(double v) => 'Rs ${v.round()}';

class _SpendingCard extends StatelessWidget {
  const _SpendingCard({required this.data});

  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final now = data.spending;
    final before = data.previousSpending;
    final change = before.total == 0
        ? null
        : (now.total - before.total) / before.total * 100;
    final categories = {
      ...now.byCategory.map((c) => c.category),
      ...before.byCategory.map((c) => c.category),
    }.toList()..sort((a, b) => a.index - b.index);
    double spendOf(Spending s, ProductCategory c) =>
        s.byCategory.where((x) => x.category == c).firstOrNull?.totalNpr ?? 0;
    final maxY = [
      for (final c in categories) ...[spendOf(now, c), spendOf(before, c)],
    ].fold<double>(0, (m, v) => v > m ? v : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _rs(now.total),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        Text(
          change == null
              ? 'Nothing spent in the previous ${data.period.days} days'
              : '${change >= 0 ? '▲' : '▼'} ${change.abs().round()}% vs the '
                    'previous ${data.period.days} days (${_rs(before.total)})',
        ),
        if (now.itemsWithoutPrice > 0)
          Text(
            '${now.itemsWithoutPrice} item${now.itemsWithoutPrice == 1 ? '' : 's'} had no price.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (maxY > 0) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: maxY * 1.15,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, _, rod, rodIndex) => BarTooltipItem(
                      '${rodIndex == 0 ? 'This period' : 'Before'}\n${_rs(rod.toY)}',
                      const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          categories[value.toInt()].label,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  for (final (i, c) in categories.indexed)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 3,
                      barRods: [
                        BarChartRodData(
                          toY: spendOf(now, c),
                          color: AppColors.primary,
                          width: 12,
                        ),
                        BarChartRodData(
                          toY: spendOf(before, c),
                          color: AppColors.unknown.withValues(alpha: 0.5),
                          width: 12,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 16,
            children: [
              _Legend(color: AppColors.primary, label: 'This period'),
              _Legend(color: AppColors.unknown, label: 'Previous period'),
            ],
          ),
          const SizedBox(height: 8),
          // The same numbers as text, for screen readers and small screens.
          for (final c in now.byCategory)
            Text('${c.category.label}: ${_rs(c.totalNpr)} (${c.items} items)'),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, color: color),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _EnergyPie extends StatelessWidget {
  const _EnergyPie({required this.data});

  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final split = energySplit(data.nutrition);
    final total = split.carbs + split.protein + split.fat;
    final missing = data.nutrition.itemsWithoutNutrition;
    final note = missing == 0
        ? null
        : Text(
            '$missing item${missing == 1 ? '' : 's'} had no nutrition data.',
            style: Theme.of(context).textTheme.bodySmall,
          );
    if (total <= 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Not enough nutrition data for this period.'),
          ?note,
        ],
      );
    }

    final parts = [
      ('Carbohydrate', split.carbs, AppColors.secondary),
      ('Protein', split.protein, AppColors.primary),
      ('Fat', split.fat, const Color(0xFF5C9EA0)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 28,
                  sections: [
                    for (final (_, kcal, color) in parts)
                      if (kcal > 0)
                        PieChartSectionData(
                          value: kcal,
                          color: color,
                          radius: 40,
                          showTitle: false,
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (label, kcal, color) in parts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: _Legend(
                        color: color,
                        label:
                            '$label ${(kcal / total * 100).round()}% '
                            '(${formatKcal(kcal)})',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        ?note,
      ],
    );
  }
}

class _LimitBars extends StatelessWidget {
  const _LimitBars({required this.data});

  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final limits = data.limits;
    if (limits == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Set up your health profile to compare with your limits.'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.go('/profile'),
            child: const Text('Set up profile'),
          ),
        ],
      );
    }

    const shown = [
      Nutrient.energy,
      Nutrient.sugars,
      Nutrient.salt,
      Nutrient.fat,
      Nutrient.satFat,
      Nutrient.protein,
      Nutrient.fiber,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          data.household == 1
              ? 'Total bought ÷ ${data.period.days} days.'
              : 'Total bought ÷ ${data.household} people ÷ '
                    '${data.period.days} days. Purchases are not the same as '
                    'what you eat, so these are estimates.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final n in shown)
          _LimitBar(
            nutrient: n,
            average: data.average(n),
            limit: limits[n],
            missing: data.nutrition.missing[n] ?? 0,
            hasData: data.withData.contains(n),
          ),
      ],
    );
  }
}

class _LimitBar extends StatelessWidget {
  const _LimitBar({
    required this.nutrient,
    required this.average,
    required this.limit,
    required this.missing,
    required this.hasData,
  });

  final Nutrient nutrient;
  final double average;
  final double limit;
  final int missing;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final n = nutrient;
    String fmt(double v) =>
        n == Nutrient.energy ? formatKcal(v) : formatGrams(v);
    final ratio = average / limit;
    // Limits: green under 80%, amber 80–100%, red above (plans.md §8.6).
    // Targets (protein, fibre): green once reached.
    final color = n.isTarget
        ? (ratio >= 1 ? AppColors.safe : AppColors.warning)
        : ratio > 1
        ? AppColors.danger
        : ratio >= limitAmberFrom
        ? AppColors.warning
        : AppColors.safe;
    final kind = n.isTarget ? 'target' : 'limit';
    final text = hasData
        ? '${n.label}: ${fmt(average)} a day, ${(ratio * 100).round()}% of '
              '${n.isTarget ? 'the' : 'your'} $kind (${fmt(limit)})'
        : '${n.label}: no data';

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text),
            if (hasData) ...[
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0, 1).toDouble(),
                  minHeight: 10,
                  color: color,
                  backgroundColor: AppColors.lightTeal,
                ),
              ),
            ],
            if (missing > 0)
              Text(
                '$missing item${missing == 1 ? '' : 's'} had no '
                '${n.label.toLowerCase()} data.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips({required this.tips});

  final List<TipRule> tips;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tips.isEmpty)
          const Text('Nothing above your limits in this period. Well done!'),
        for (final t in tips)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightTeal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.text),
                      const SizedBox(height: 4),
                      Text('Source: ${t.source}', style: small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Text(tipsDisclaimer, style: small),
      ],
    );
  }
}
