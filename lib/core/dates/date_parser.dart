/// Finds manufacture and expiry dates in OCR text (plans.md §8.3).
///
/// Pure Dart, no Flutter: the result is always shown to the user to confirm.
library;

import '../db/enums.dart';
import 'bs_ad.dart';

/// What a printed date is, judging by the word before it.
enum DateLabel { expiry, bestBefore, manufactured, unknown }

class DateCandidate {
  const DateCandidate({
    required this.date,
    required this.label,
    required this.isBs,
    required this.raw,
  });

  /// AD calendar day (midnight UTC), already converted if it was printed in BS.
  final DateTime date;
  final DateLabel label;

  /// True if the packet printed it in Bikram Sambat.
  final bool isBs;

  /// The text it was read from, e.g. "2082/05/10".
  final String raw;

  @override
  String toString() => 'DateCandidate($label, $date, bs: $isBs, "$raw")';
}

class ParsedDates {
  const ParsedDates(this.candidates, {this.bestBeforeMonths});

  /// Every date found, in the order printed.
  final List<DateCandidate> candidates;

  /// N from "best before N months (from manufacture)", if printed.
  final int? bestBeforeMonths;

  DateCandidate? _first(DateLabel label) =>
      candidates.where((c) => c.label == label).firstOrNull;

  DateCandidate? get manufactured => _first(DateLabel.manufactured);

  /// Best guess at the expiry: a labelled expiry or best-before date, else
  /// manufacture + N months, else the latest unlabelled date.
  ({DateTime date, ExpiryKind kind, ExpirySource source})? get expiry {
    if (_first(DateLabel.expiry) case final c?) {
      return (date: c.date, kind: ExpiryKind.expiry, source: ExpirySource.ocr);
    }
    if (_first(DateLabel.bestBefore) case final c?) {
      return (
        date: c.date,
        kind: ExpiryKind.bestBefore,
        source: ExpirySource.ocr,
      );
    }
    final mfd = manufactured;
    final months = bestBeforeMonths;
    if (mfd != null && months != null) {
      return (
        date: addMonths(mfd.date, months),
        kind: ExpiryKind.bestBefore,
        source: ExpirySource.computed,
      );
    }
    final unlabelled = candidates.where((c) => c.label == DateLabel.unknown);
    if (unlabelled.isEmpty) return null;
    final latest = unlabelled.reduce((a, b) => a.date.isAfter(b.date) ? a : b);
    // A lone unlabelled date older than a labelled manufacture date isn't it.
    if (mfd != null && !latest.date.isAfter(mfd.date)) return null;
    return (
      date: latest.date,
      kind: ExpiryKind.expiry,
      source: ExpirySource.ocr,
    );
  }
}

const _devanagariDigits = '०१२३४५६७८९';

/// Devanagari digits to 0-9, upper case (step 0).
String normaliseOcrText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final i = _devanagariDigits.indexOf(ch);
    buffer.write(i >= 0 ? '$i' : ch);
  }
  return buffer.toString().toUpperCase();
}

// Keywords (step 1). Longer phrases first so "BEST BEFORE" wins over "BB".
const _keywords = <(String, DateLabel)>[
  ('BEST BEFORE', DateLabel.bestBefore),
  ('BEST BY', DateLabel.bestBefore),
  ('BBE', DateLabel.bestBefore),
  ('BB', DateLabel.bestBefore),
  ('USE BY', DateLabel.expiry),
  ('USE BEFORE', DateLabel.expiry),
  ('EXPIRY', DateLabel.expiry),
  ('EXPIRES', DateLabel.expiry),
  ('EXP', DateLabel.expiry),
  ('MANUFACTURED', DateLabel.manufactured),
  ('MFD', DateLabel.manufactured),
  ('MFG', DateLabel.manufactured),
  ('PKD', DateLabel.manufactured),
  ('PACKED', DateLabel.manufactured),
  ('PROD', DateLabel.manufactured),
];

final _keywordPattern = RegExp(
  r'(?<![A-Z])(' +
      _keywords.map((k) => RegExp.escape(k.$1)).join('|') +
      r')(?![A-Z]{2})',
);

const _monthNames = {
  'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, //
  'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12,
};

const _sep = r'\s?[/\-.]\s?';
// Date patterns (step 2), most specific first.
final _ymd = RegExp('(?<!\\d)(\\d{4})$_sep(\\d{1,2})$_sep(\\d{1,2})(?!\\d)');
final _dmy = RegExp(
  '(?<!\\d)(\\d{1,2})$_sep(\\d{1,2})$_sep(\\d{4}|\\d{2})(?!\\d)',
);
final _named = RegExp(
  r"(?<!\d)(?:(\d{1,2})[\s\-/.]*)?(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[A-Z]*\.?[\s\-/.']*(\d{4}|\d{2})(?!\d)",
);
final _my = RegExp(
  '(?<![\\d/\\-.])(\\d{1,2})$_sep(\\d{4}|\\d{2})(?![\\d/\\-.])',
);
final _months = RegExp(
  r'(?:BEST BEFORE|BEST BY|USE BEFORE|USE WITHIN|USE BY|EXPIRY|EXP|BB)[^0-9\n]{0,12}(\d{1,2})\s*MONTHS?',
);

/// A year as printed, resolved to (year, isBs), or null if it can't be a
/// food date (step 3). 2070–2099 or 70–99 means BS; 2000–2069 or 00–69 AD.
(int, bool)? _year(String text) {
  final n = int.parse(text);
  if (text.length == 2) return n >= 70 ? (2000 + n, true) : (2000 + n, false);
  if (n >= 2070 && n <= 2099) return (n, true);
  if (n >= 2000 && n < 2070) return (n, false);
  return null;
}

ParsedDates parseDates(String ocrText) {
  final text = normaliseOcrText(ocrText);

  // A date found in the text. Its label is decided afterwards, once every
  // date's position is known; month-only dates need it to pick the day.
  final found = <({Match m, bool isBs, DateTime? Function(DateLabel) date})>[];

  bool overlaps(Match m) =>
      found.any((f) => m.start < f.m.end && m.end > f.m.start);

  void add(Match m, bool isBs, DateTime? Function(DateLabel) date) {
    if (!overlaps(m)) found.add((m: m, isBs: isBs, date: date));
  }

  DateTime? resolve(int year, int month, int day, bool isBs) =>
      isBs ? bsToAd(year, month, day) : adDate(year, month, day);

  // YYYY/MM/DD: common for BS dates, e.g. 2082/05/10.
  for (final m in _ymd.allMatches(text)) {
    final y = _year(m[1]!);
    if (y == null) continue;
    final date = resolve(y.$1, int.parse(m[2]!), int.parse(m[3]!), y.$2);
    add(m, y.$2, (_) => date);
  }

  // DD/MM/YYYY and DD-MM-YY. Day first, as printed in Nepal and India; a
  // month above 12 means it was printed month first.
  for (final m in _dmy.allMatches(text)) {
    final y = _year(m[3]!);
    if (y == null) continue;
    var day = int.parse(m[1]!);
    var month = int.parse(m[2]!);
    if (month > 12 && day <= 12) (day, month) = (month, day);
    final date = resolve(y.$1, month, day, y.$2);
    add(m, y.$2, (_) => date);
  }

  // 12 JAN 2027, JAN 2027, JAN'27. Month names are always AD.
  for (final m in _named.allMatches(text)) {
    final y = _year(m[3]!);
    if (y == null || y.$2) continue;
    final month = _monthNames[m[2]!]!;
    if (m[1] != null) {
      final date = adDate(y.$1, month, int.parse(m[1]!));
      add(m, false, (_) => date);
    } else {
      add(
        m,
        false,
        (label) => _monthOnly(y.$1, month, isBs: false, label: label),
      );
    }
  }

  // MM/YYYY: month only. "10.30" or "12.50" could be a time or a price, so
  // a two-digit year needs a keyword in front and a / or - separator.
  for (final m in _my.allMatches(text)) {
    final y = _year(m[2]!);
    final month = int.parse(m[1]!);
    if (y == null || month < 1 || month > 12) continue;
    final shortYear = m[2]!.length == 2;
    if (shortYear && m[0]!.contains('.')) continue;
    add(m, y.$2, (label) {
      if (shortYear && label == DateLabel.unknown) return null;
      return _monthOnly(y.$1, month, isBs: y.$2, label: label);
    });
  }

  found.sort((a, b) => a.m.start.compareTo(b.m.start));
  final candidates = <DateCandidate>[];
  var previousEnd = 0;
  for (final f in found) {
    final label = _labelBefore(text, f.m.start, notBefore: previousEnd);
    previousEnd = f.m.end;
    final date = f.date(label);
    if (date == null) continue;
    candidates.add(
      DateCandidate(
        date: date,
        label: label,
        isBs: f.isBs,
        raw: f.m[0]!.trim(),
      ),
    );
  }

  final months = _months.firstMatch(text);
  final n = months == null ? null : int.parse(months[1]!);
  return ParsedDates(
    candidates,
    bestBeforeMonths: n != null && n > 0 && n <= 60 ? n : null,
  );
}

/// A month-only date: the last day for an expiry, the first for manufacture.
DateTime? _monthOnly(
  int year,
  int month, {
  required bool isBs,
  required DateLabel label,
}) {
  final first = label == DateLabel.manufactured;
  if (isBs) {
    if (!isValidBs(year, month, 1)) return null;
    return bsToAd(year, month, first ? 1 : bsDaysInMonth(year, month));
  }
  return first ? adDate(year, month, 1) : DateTime.utc(year, month + 1, 0);
}

/// The nearest keyword before [start], on the same line or the line above,
/// but not before the end of the previous date ([notBefore]).
DateLabel _labelBefore(String text, int start, {required int notBefore}) {
  if (start == 0) return DateLabel.unknown;
  var from = text.lastIndexOf('\n', start - 1);
  if (from > 0) from = text.lastIndexOf('\n', from - 1);
  from = from < 0 ? 0 : from + 1;
  if (from < notBefore) from = notBefore;
  final window = text.substring(from, start);
  final matches = _keywordPattern.allMatches(window).toList();
  if (matches.isEmpty) return DateLabel.unknown;
  final word = matches.last[1]!;
  return _keywords.firstWhere((k) => k.$1 == word).$2;
}
