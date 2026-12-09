import '../../core/dates/bs_ad.dart';
import '../settings/settings_provider.dart';

enum PeriodKind { week, month, custom }

/// A span of whole days on this phone: [start] inclusive, [end] exclusive,
/// both local midnights (plans.md §8.6).
class Period {
  const Period(this.kind, this.start, this.end, this.label);

  final PeriodKind kind;
  final DateTime start;
  final DateTime end;
  final String label;

  /// Rounded, so a daylight-saving hour elsewhere doesn't change the count.
  int get days => (end.difference(start).inHours / 24).round();

  /// The same number of days just before this one, for comparisons.
  Period previous() {
    final s = _addDays(start, -days);
    return Period(kind, s, start, 'previous $days days');
  }

  @override
  bool operator ==(Object other) =>
      other is Period &&
      other.kind == kind &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(kind, start, end);
}

DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Sunday to Saturday, the week used in Nepal.
Period thisWeek(DateTime now) {
  final today = _midnight(now);
  final start = _addDays(today, -(today.weekday % 7)); // Sunday = 7 -> 0
  return Period(PeriodKind.week, start, _addDays(start, 7), 'This week');
}

/// The current calendar month, in BS or AD depending on [display].
Period thisMonth(DateTime now, DateDisplay display) {
  final today = _midnight(now);
  if (display == DateDisplay.bs) {
    final bs = adToBs(DateTime.utc(today.year, today.month, today.day));
    final first = bsToAd(bs.year, bs.month, 1)!;
    final start = DateTime(first.year, first.month, first.day);
    final end = _addDays(start, bsDaysInMonth(bs.year, bs.month));
    return Period(
      PeriodKind.month,
      start,
      end,
      '${bsMonthNames[bs.month - 1]} ${bs.year}',
    );
  }
  final start = DateTime(today.year, today.month);
  return Period(
    PeriodKind.month,
    start,
    DateTime(today.year, today.month + 1),
    '${adMonthNames[today.month - 1]} ${today.year}',
  );
}

/// From [first] to [last], both days included.
Period customPeriod(DateTime first, DateTime last, DateDisplay display) {
  final start = _midnight(first);
  final end = _addDays(_midnight(last), 1);
  String f(DateTime d) =>
      formatDate(DateTime.utc(d.year, d.month, d.day), display);
  return Period(PeriodKind.custom, start, end, '${f(start)} – ${f(last)}');
}
