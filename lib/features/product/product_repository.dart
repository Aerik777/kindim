import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openfoodfacts/openfoodfacts.dart' as off;

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/db/enums.dart';
import 'off_mapper.dart';
import 'off_product_source.dart';

/// The result of looking up a barcode.
sealed class ProductLookup {
  const ProductLookup();
}

final class ProductFound extends ProductLookup {
  const ProductFound(this.product, {this.mayBeOutdated = false});

  final Product product;

  /// True when an old cached copy was used because Open Food Facts couldn't
  /// be reached (plans.md §8.1 step 2.3).
  final bool mayBeOutdated;
}

final class ProductNotFound extends ProductLookup {
  const ProductNotFound(this.barcode, {this.offline = false});

  final String barcode;

  /// True if the lookup failed because Open Food Facts couldn't be reached,
  /// rather than because it doesn't know the product.
  final bool offline;
}

/// Finds products: local cache first, then Open Food Facts (plans.md §8.1).
class ProductRepository {
  ProductRepository(this._db, this._off, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final OffProductSource _off;
  final DateTime Function() _clock;

  /// Cached Open Food Facts data younger than this is used without a refresh.
  static const freshFor = Duration(days: 30);

  Future<ProductLookup> getByBarcode(String barcode) async {
    final now = _clock().toUtc();
    final cached = await _activeByBarcode(barcode);

    // 1. Fresh enough in the cache: no network needed.
    if (cached != null && _isFresh(cached, now)) return ProductFound(cached);

    // 2. Ask Open Food Facts.
    final off.Product? remote;
    try {
      remote = await _off.fetch(barcode);
    } catch (_) {
      // 3. Offline or OFF unavailable: fall back to an old copy if there is one.
      return cached != null
          ? ProductFound(cached, mayBeOutdated: true)
          : ProductNotFound(barcode, offline: true);
    }

    // 4. OFF doesn't know it: keep any old copy, else the user adds it by hand.
    if (remote == null) {
      return cached != null ? ProductFound(cached) : ProductNotFound(barcode);
    }

    final saved = await _saveByBarcode(
      productFromOff(remote, barcode: barcode, now: now),
    );
    return ProductFound(saved);
  }

  /// Products the user created are never replaced by Open Food Facts data.
  bool _isFresh(Product p, DateTime now) {
    if (p.source == ProductSource.custom) return true;
    final fetched = p.fetchedAt;
    return fetched != null && now.difference(fetched) < freshFor;
  }

  Future<Product?> _activeByBarcode(String barcode) =>
      (_db.select(_db.products)
            ..where((p) => p.barcode.equals(barcode) & p.deletedAt.isNull()))
          .getSingleOrNull();

  /// Saves a product the user typed in (plans.md §8.1 step 2.4, F3).
  ///
  /// [data] holds the form fields; source, barcode and timestamps are set here.
  Future<Product> saveCustom(String barcode, ProductsCompanion data) {
    final now = _clock().toUtc();
    return _saveByBarcode(
      data.copyWith(
        barcode: Value(barcode),
        source: const Value(ProductSource.custom),
        fetchedAt: const Value(null),
        updatedAt: Value(now),
        deletedAt: const Value(null),
      ),
    );
  }

  /// Active products for these barcodes, keyed by barcode.
  Future<Map<String, Product>> activeByBarcodes(
    Iterable<String> barcodes,
  ) async {
    final rows = await (_db.select(
      _db.products,
    )..where((p) => p.barcode.isIn(barcodes) & p.deletedAt.isNull())).get();
    return {for (final p in rows) p.barcode!: p};
  }

  /// Updates the existing row for this barcode, restoring it if it was
  /// soft-deleted (plans.md §7), or inserts a new one.
  Future<Product> _saveByBarcode(ProductsCompanion data) {
    return _db.transaction(() async {
      final rows = await (_db.select(
        _db.products,
      )..where((p) => p.barcode.equals(data.barcode.value!))).get();
      // Prefer the active row; otherwise the most recently changed deleted one.
      rows.sort((a, b) {
        if ((a.deletedAt == null) != (b.deletedAt == null)) {
          return a.deletedAt == null ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
      final existing = rows.firstOrNull;

      if (existing == null) {
        return _db.into(_db.products).insertReturning(data);
      }
      final updated = await (_db.update(
        _db.products,
      )..where((p) => p.id.equals(existing.id))).writeReturning(data);
      return updated.single;
    });
  }
}

final offProductSourceProvider = Provider<OffProductSource>(
  (ref) => const OffProductSource(),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(
    ref.watch(databaseProvider),
    ref.watch(offProductSourceProvider),
  ),
);
