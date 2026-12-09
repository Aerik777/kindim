import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/db/app_database.dart';
import '../product/product_repository.dart';

class RecentScan {
  const RecentScan(this.product, this.scannedAt);

  final Product product;
  final DateTime scannedAt;
}

typedef _Entry = ({String barcode, DateTime at});

/// The last products the user looked up, newest first (plans.md §6.3).
///
/// Barcodes and times are kept in shared_preferences (on this phone only,
/// never synced); product details come from the products table.
class RecentScansNotifier extends AsyncNotifier<List<RecentScan>> {
  static const _key = 'recent_scans';
  static const maxItems = 10;

  @override
  Future<List<RecentScan>> build() async {
    final entries = await _load();
    final products = await ref
        .read(productRepositoryProvider)
        .activeByBarcodes(entries.map((e) => e.barcode));
    return [
      for (final e in entries)
        if (products[e.barcode] case final product?) RecentScan(product, e.at),
    ];
  }

  /// Moves [barcode] to the top of the list.
  Future<void> record(String barcode) async {
    final entries = await _load()
      ..removeWhere((e) => e.barcode == barcode)
      ..insert(0, (barcode: barcode, at: DateTime.now().toUtc()));
    final kept = entries.take(maxItems);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([
        for (final e in kept)
          {'barcode': e.barcode, 'at': e.at.toIso8601String()},
      ]),
    );
    ref.invalidateSelf();
  }

  Future<List<_Entry>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          (
            barcode: e['barcode'] as String,
            at: DateTime.parse(e['at'] as String),
          ),
      ];
    } on Object {
      return []; // Unreadable data: start a fresh list.
    }
  }
}

final recentScansProvider =
    AsyncNotifierProvider<RecentScansNotifier, List<RecentScan>>(
      RecentScansNotifier.new,
    );
