/// Small display helpers shared by several screens.
library;

/// "—" when unknown, otherwise grams with sensible precision: 0.11, 3.2, 18.
String formatGrams(double? grams) {
  if (grams == null) return '—';
  if (grams == 0) return '0 g';
  if (grams < 1) return '${_trim(grams.toStringAsFixed(2))} g';
  if (grams < 10) return '${_trim(grams.toStringAsFixed(1))} g';
  return '${grams.round()} g';
}

String formatKcal(double? kcal) => kcal == null ? '—' : '${kcal.round()} kcal';

String _trim(String s) =>
    s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

/// "Just now", "5 min ago", "3 h ago", "Yesterday", "4 days ago" or "9 Dec".
String timeAgo(DateTime time, DateTime now) {
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays < 2) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = time.toLocal();
  return '${local.day} ${months[local.month - 1]}';
}
