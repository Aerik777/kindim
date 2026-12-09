import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/utils/formatting.dart';

void main() {
  test('formatGrams', () {
    expect(formatGrams(null), '—');
    expect(formatGrams(0), '0 g');
    expect(formatGrams(0.107), '0.11 g');
    expect(formatGrams(0.5), '0.5 g');
    expect(formatGrams(3.2), '3.2 g');
    expect(formatGrams(3.0), '3 g');
    expect(formatGrams(56.3), '56 g');
  });

  test('formatKcal', () {
    expect(formatKcal(null), '—');
    expect(formatKcal(539.4), '539 kcal');
  });

  test('timeAgo', () {
    final now = DateTime(2026, 12, 9, 12);
    expect(timeAgo(now.subtract(const Duration(seconds: 20)), now), 'Just now');
    expect(timeAgo(now.subtract(const Duration(minutes: 5)), now), '5 min ago');
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now), '3 h ago');
    expect(timeAgo(now.subtract(const Duration(hours: 30)), now), 'Yesterday');
    expect(timeAgo(now.subtract(const Duration(days: 4)), now), '4 days ago');
    expect(timeAgo(DateTime(2026, 11, 20, 12), now), '20 Nov');
  });
}
