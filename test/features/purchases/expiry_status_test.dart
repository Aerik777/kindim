import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/purchases/expiry_status.dart';

void main() {
  final today = DateTime.utc(2026, 12, 9);
  DateTime inDays(int n) => today.add(Duration(days: n));

  ExpiryStatus status(DateTime? date, {ExpiryKind kind = ExpiryKind.expiry}) =>
      expiryStatus(expiryDate: date, kind: kind, today: today, soonDays: 3);

  test('no date is unknown', () {
    expect(status(null), ExpiryStatus.unknown);
  });

  test('after the date: expired or past best before', () {
    expect(status(inDays(-1)), ExpiryStatus.expired);
    expect(
      status(inDays(-1), kind: ExpiryKind.bestBefore),
      ExpiryStatus.pastBestBefore,
    );
  });

  test('on the day and up to N days before is expiring soon', () {
    expect(status(inDays(0)), ExpiryStatus.expiringSoon);
    expect(status(inDays(3)), ExpiryStatus.expiringSoon);
    expect(status(inDays(4)), ExpiryStatus.safe);
  });

  test('the "soon" window is configurable', () {
    expect(
      expiryStatus(
        expiryDate: inDays(6),
        kind: ExpiryKind.expiry,
        today: today,
        soonDays: 7,
      ),
      ExpiryStatus.expiringSoon,
    );
  });

  test('a date stored as local time still counts whole days', () {
    expect(daysLeft(inDays(2).toLocal(), today), 2);
  });

  test('messages', () {
    String msg(ExpiryStatus s, DateTime? d) => expiryMessage(
      status: s,
      expiryDate: d,
      today: today,
      format: (d) => '${d.day}/${d.month}',
    );
    expect(msg(ExpiryStatus.unknown, null), 'Add an expiry date');
    expect(msg(ExpiryStatus.expired, inDays(-1)), 'Do not eat');
    expect(
      msg(ExpiryStatus.pastBestBefore, inDays(-1)),
      'Check quality before eating',
    );
    expect(msg(ExpiryStatus.expiringSoon, inDays(0)), 'Use today');
    expect(msg(ExpiryStatus.expiringSoon, inDays(1)), 'Use by tomorrow');
    expect(msg(ExpiryStatus.expiringSoon, inDays(2)), 'Use within 2 days');
    expect(msg(ExpiryStatus.safe, inDays(10)), 'Good until 19/12');
  });
}
