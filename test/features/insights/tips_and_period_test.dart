import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/core/nutrition/nutrition_rules.dart';
import 'package:kindim/features/insights/period.dart';
import 'package:kindim/features/insights/tips_engine.dart';
import 'package:kindim/features/profile/limits_calculator.dart';
import 'package:kindim/features/settings/settings_provider.dart';

void main() {
  group('tips engine', () {
    const limits = DailyLimits({
      Nutrient.energy: 2000,
      Nutrient.sugars: 50,
      Nutrient.fat: 66,
      Nutrient.satFat: 22,
      Nutrient.salt: 5,
      Nutrient.protein: 58,
      Nutrient.fiber: 25,
    });
    final normal = {
      Nutrient.sugars: 20.0,
      Nutrient.fat: 30.0,
      Nutrient.satFat: 10.0,
      Nutrient.salt: 3.0,
      Nutrient.fiber: 30.0,
    };

    List<String> ids(
      Map<Nutrient, double> over, {
      List<HealthCondition> conditions = const [],
      Set<Nutrient>? hasData,
    }) => tipsFor(
      TipInput(
        averages: {...normal, ...over},
        limits: limits,
        conditions: conditions,
        hasData: hasData ?? Nutrient.values.toSet(),
      ),
    ).map((t) => t.id).toList();

    test('nothing over the limits: no tips', () {
      expect(ids({}), isEmpty);
    });

    test('sugar over the limit', () {
      expect(ids({Nutrient.sugars: 60}), ['sugar']);
    });

    test('sugar + diabetes adds the specific tip first', () {
      expect(
        ids({Nutrient.sugars: 60}, conditions: [HealthCondition.diabetes]),
        ['sugar_diabetes', 'sugar'],
      );
    });

    test('salt, with and without high blood pressure', () {
      expect(ids({Nutrient.salt: 6}), ['salt']);
      expect(
        ids({Nutrient.salt: 6}, conditions: [HealthCondition.hypertension]),
        ['salt_bp', 'salt'],
      );
    });

    test('saturated fat + high cholesterol suggests oils', () {
      expect(
        ids(
          {Nutrient.satFat: 30},
          conditions: [HealthCondition.highCholesterol],
        ),
        ['satfat_cholesterol', 'satfat'],
      );
    });

    test('fibre under the target', () {
      expect(ids({Nutrient.fiber: 10}), ['fiber']);
    });

    test('no tips about nutrients with no data', () {
      expect(
        ids({Nutrient.fiber: 0}, hasData: {Nutrient.sugars, Nutrient.salt}),
        isEmpty,
      );
    });

    test('every rule names a source', () {
      for (final r in tipRules) {
        expect(r.source, isNotEmpty, reason: r.id);
      }
      expect(tipsDisclaimer, contains('not medical advice'));
    });
  });

  group('periods', () {
    test('this week runs Sunday to Saturday', () {
      // Wednesday 9 Dec 2026.
      final w = thisWeek(DateTime(2026, 12, 9, 15));
      expect(w.start, DateTime(2026, 12, 6));
      expect(w.end, DateTime(2026, 12, 13));
      expect(w.days, 7);
      // On a Sunday the week starts that day.
      expect(thisWeek(DateTime(2026, 12, 6, 8)).start, DateTime(2026, 12, 6));
      // On a Saturday it started 6 days earlier.
      expect(thisWeek(DateTime(2026, 12, 12)).start, DateTime(2026, 12, 6));
    });

    test('AD month', () {
      final m = thisMonth(DateTime(2026, 2, 10), DateDisplay.ad);
      expect(m.start, DateTime(2026, 2));
      expect(m.days, 28);
      expect(m.label, 'Feb 2026');
    });

    test('BS month follows the BS calendar', () {
      final m = thisMonth(DateTime(2026, 12, 9), DateDisplay.bs);
      expect(m.days, inInclusiveRange(29, 32));
      expect(m.start.isBefore(DateTime(2026, 12, 9)), isTrue);
      expect(m.end.isAfter(DateTime(2026, 12, 9)), isTrue);
      expect(m.label, contains('208'));
    });

    test('custom includes both days; previous is the same length before', () {
      final p = customPeriod(
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 10),
        DateDisplay.ad,
      );
      expect(p.days, 10);
      final prev = p.previous();
      expect(prev.end, p.start);
      expect(prev.days, 10);
    });
  });
}
