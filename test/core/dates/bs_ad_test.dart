import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/dates/bs_ad.dart';
import 'package:kindim/features/settings/settings_provider.dart';

void main() {
  group('BS <-> AD', () {
    test('known date converts both ways', () {
      // 15 Baishakh 2080 BS = 28 April 2023 AD (nepali_utils docs).
      expect(bsToAd(2080, 1, 15), DateTime.utc(2023, 4, 28));
      expect(adToBs(DateTime.utc(2023, 4, 28)), (
        year: 2080,
        month: 1,
        day: 15,
      ));
    });

    test('round trip over a whole BS year', () {
      for (var m = 1; m <= 12; m++) {
        for (var d = 1; d <= bsDaysInMonth(2083, m); d++) {
          final ad = bsToAd(2083, m, d)!;
          expect(adToBs(ad), (year: 2083, month: m, day: d));
        }
      }
    });

    test('day 32 is valid only in months that have it', () {
      final with32 = [
        for (var y = 2075; y <= 2090; y++)
          for (var m = 1; m <= 12; m++)
            if (bsDaysInMonth(y, m) == 32) (y, m),
      ];
      expect(with32, isNotEmpty, reason: 'some BS months have 32 days');
      final (y, m) = with32.first;
      expect(isValidBs(y, m, 32), isTrue);
      expect(bsToAd(y, m, 32), isNotNull);
      expect(isValidBs(y, m, 33), isFalse);
      // Months with fewer days reject 32.
      final short = [
        for (var m = 1; m <= 12; m++)
          if (bsDaysInMonth(2083, m) < 32) m,
      ].first;
      expect(isValidBs(2083, short, 32), isFalse);
    });

    test('invalid BS dates are rejected', () {
      expect(bsToAd(2083, 13, 1), isNull);
      expect(bsToAd(2083, 0, 1), isNull);
      expect(bsToAd(2083, 1, 0), isNull);
    });
  });

  test('adDate rejects impossible dates', () {
    expect(adDate(2027, 2, 29), isNull);
    expect(adDate(2028, 2, 29), DateTime.utc(2028, 2, 29));
    expect(adDate(2027, 13, 1), isNull);
  });

  test('asDate keeps the calendar day of a UTC midnight', () {
    final d = DateTime.utc(2027, 1, 12);
    expect(asDate(d), d);
    expect(asDate(d.toLocal()), d);
  });

  group('addMonths', () {
    test('simple', () {
      expect(
        addMonths(DateTime.utc(2026, 3, 15), 9),
        DateTime.utc(2026, 12, 15),
      );
      expect(addMonths(DateTime.utc(2026, 6, 1), 12), DateTime.utc(2027, 6, 1));
    });
    test('clamps to the end of the month', () {
      expect(
        addMonths(DateTime.utc(2027, 1, 31), 1),
        DateTime.utc(2027, 2, 28),
      );
      expect(
        addMonths(DateTime.utc(2027, 8, 31), 1),
        DateTime.utc(2027, 9, 30),
      );
    });
  });

  test('formatDate', () {
    final d = DateTime.utc(2023, 4, 28);
    expect(formatDate(d, DateDisplay.ad), '28 Apr 2023');
    expect(formatDate(d, DateDisplay.bs), '15 Baishakh 2080 BS');
    expect(formatDateOther(d, DateDisplay.bs), '28 Apr 2023');
  });
}
