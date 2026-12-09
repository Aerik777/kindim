/// Expiry status (plans.md §8.3), worked out when shown and never stored.
library;

import '../../core/dates/bs_ad.dart';
import '../../core/db/enums.dart';

enum ExpiryStatus { unknown, expired, pastBestBefore, expiringSoon, safe }

/// The status of an item with [expiryDate] on [today] (both calendar days).
ExpiryStatus expiryStatus({
  required DateTime? expiryDate,
  required ExpiryKind kind,
  required DateTime today,
  required int soonDays,
}) {
  if (expiryDate == null) return ExpiryStatus.unknown;
  final left = daysLeft(expiryDate, today);
  if (left < 0) {
    return kind == ExpiryKind.expiry
        ? ExpiryStatus.expired
        : ExpiryStatus.pastBestBefore;
  }
  if (left <= soonDays) return ExpiryStatus.expiringSoon;
  return ExpiryStatus.safe;
}

/// Whole days from [today] to [expiryDate]: 0 on the day, negative after.
int daysLeft(DateTime expiryDate, DateTime today) =>
    asDate(expiryDate).difference(asDate(today)).inDays;

extension ExpiryStatusText on ExpiryStatus {
  String get label => switch (this) {
    ExpiryStatus.unknown => 'No date',
    ExpiryStatus.expired => 'Expired',
    ExpiryStatus.pastBestBefore => 'Past best before',
    ExpiryStatus.expiringSoon => 'Expiring soon',
    ExpiryStatus.safe => 'Safe',
  };
}

/// The message under the status, e.g. "Use within 2 days".
String expiryMessage({
  required ExpiryStatus status,
  required DateTime? expiryDate,
  required DateTime today,
  required String Function(DateTime) format,
}) {
  switch (status) {
    case ExpiryStatus.unknown:
      return 'Add an expiry date';
    case ExpiryStatus.expired:
      return 'Do not eat';
    case ExpiryStatus.pastBestBefore:
      return 'Check quality before eating';
    case ExpiryStatus.expiringSoon:
      final left = daysLeft(expiryDate!, today);
      return switch (left) {
        0 => 'Use today',
        1 => 'Use by tomorrow',
        _ => 'Use within $left days',
      };
    case ExpiryStatus.safe:
      return 'Good until ${format(expiryDate!)}';
  }
}
