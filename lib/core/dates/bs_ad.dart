/// Calendar dates in AD and Bikram Sambat (plans.md §3.3, §7).
///
/// A date without a time (expiry, manufacture) is stored as midnight UTC of
/// that AD calendar day, e.g. 2027-01-12T00:00:00Z.
library;

import 'package:nepali_utils/nepali_utils.dart';

import '../../features/settings/settings_provider.dart';

/// The AD calendar day of [date], as midnight UTC.
///
/// Works for values read back from the database whether Drift returns them
/// in UTC or local time.
DateTime asDate(DateTime date) {
  final u = date.toUtc();
  return DateTime.utc(u.year, u.month, u.day);
}

/// Today's calendar day on this phone, as midnight UTC.
DateTime todayDate([DateTime? now]) {
  final n = now ?? DateTime.now();
  return DateTime.utc(n.year, n.month, n.day);
}

/// A valid AD date, or null (e.g. 31 Feb).
DateTime? adDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1) return null;
  final d = DateTime.utc(year, month, day);
  return d.month == month && d.day == day ? d : null;
}

/// First and last BS years this app accepts in pickers and OCR.
const bsMinYear = 2060;
const bsMaxYear = 2100;

/// Number of days in a BS month (29 to 32).
int bsDaysInMonth(int year, int month) => NepaliDateTime(year, month).totalDays;

/// Whether year/month/day is a real BS date. Uses BS rules (day 32 is valid
/// in some months), never AD ones.
bool isValidBs(int year, int month, int day) {
  if (year < NepaliDateTime.minYear || year > NepaliDateTime.maxYear) {
    return false;
  }
  if (month < 1 || month > 12 || day < 1) return false;
  return day <= bsDaysInMonth(year, month);
}

/// Converts a BS date to its AD calendar day, or null if it isn't valid.
DateTime? bsToAd(int year, int month, int day) {
  if (!isValidBs(year, month, day)) return null;
  final ad = NepaliDateTime(year, month, day).toDateTime();
  return DateTime.utc(ad.year, ad.month, ad.day);
}

/// The BS year, month and day of an AD calendar day.
({int year, int month, int day}) adToBs(DateTime date) {
  final d = asDate(date);
  final bs = DateTime(d.year, d.month, d.day).toNepaliDateTime();
  return (year: bs.year, month: bs.month, day: bs.day);
}

const bsMonthNames = [
  'Baishakh', 'Jestha', 'Asar', 'Shrawan', 'Bhadra', 'Asoj', //
  'Kartik', 'Mangsir', 'Poush', 'Magh', 'Falgun', 'Chaitra',
];

const adMonthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Jan 2027" or "28 Poush 2083 BS".
String formatDate(DateTime date, DateDisplay display) {
  final d = asDate(date);
  return switch (display) {
    DateDisplay.ad => '${d.day} ${adMonthNames[d.month - 1]} ${d.year}',
    DateDisplay.bs => () {
      final bs = adToBs(d);
      return '${bs.day} ${bsMonthNames[bs.month - 1]} ${bs.year} BS';
    }(),
  };
}

/// The other calendar, for showing both: "= 12 Jan 2027".
String formatDateOther(DateTime date, DateDisplay display) => formatDate(
  date,
  display == DateDisplay.ad ? DateDisplay.bs : DateDisplay.ad,
);

/// [date] plus [months] calendar months. The day is clamped to the end of
/// the month, so 31 Jan + 1 month = 28 or 29 Feb (plans.md §8.3,
/// "best before N months from manufacture").
DateTime addMonths(DateTime date, int months) {
  final d = asDate(date);
  final total = d.year * 12 + (d.month - 1) + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(year, month, d.day > lastDay ? lastDay : d.day);
}
