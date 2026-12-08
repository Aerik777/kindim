import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentScan {
  const RecentScan(this.name, this.brand, this.scannedAgo);

  final String name;
  final String brand;
  final String scannedAgo;
}

/// SAMPLE DATA. On Day 5, replace this with recent products from the Drift cache.
final recentScansProvider = Provider<List<RecentScan>>((ref) {
  return const [
    RecentScan('Wai Wai Noodles', 'CG Foods', '2 hours ago'),
    RecentScan('Britannia Marie Gold', 'Britannia', 'Yesterday'),
  ];
});
