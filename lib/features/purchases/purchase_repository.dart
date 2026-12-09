import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import '../../core/db/enums.dart';
import '../expiry/reminders.dart';

/// What the add-purchase sheet collects (plans.md §8.2).
class PurchaseInput {
  const PurchaseInput({
    this.quantity = 1,
    this.priceNpr,
    this.mfgDate,
    this.expiryDate,
    this.expiryKind = ExpiryKind.expiry,
    this.expirySource,
  });

  final int quantity;

  /// Total price paid, not per pack.
  final double? priceNpr;
  final DateTime? mfgDate;
  final DateTime? expiryDate;
  final ExpiryKind expiryKind;
  final ExpirySource? expirySource;

  PurchasesCompanion _fields() => PurchasesCompanion(
    quantity: Value(quantity),
    priceNpr: Value(priceNpr),
    mfgDate: Value(mfgDate),
    expiryDate: Value(expiryDate),
    expiryKind: Value(expiryKind),
    expirySource: Value(expiryDate == null ? null : expirySource),
  );

  factory PurchaseInput.from(Purchase p) => PurchaseInput(
    quantity: p.quantity,
    priceNpr: p.priceNpr,
    mfgDate: p.mfgDate,
    expiryDate: p.expiryDate,
    expiryKind: p.expiryKind,
    expirySource: p.expirySource,
  );
}

/// Per-pack amount from a per-100 g value, or null if either is unknown.
double? perPack(double? per100g, double? packSizeG) =>
    per100g == null || packSizeG == null ? null : per100g * packSizeG / 100;

/// Purchases: add, edit, soft delete, mark consumed, watch (plans.md §8.2).
/// Every change also updates the item's expiry reminders.
class PurchaseRepository {
  PurchaseRepository(this._db, this._reminders, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final Reminders _reminders;
  final DateTime Function() _clock;

  DateTime get _now => _clock().toUtc();

  /// Saves a purchase of [product], copying its name, category and
  /// per-pack nutrition so insights never depend on the product cache.
  Future<Purchase> addFromProduct(Product product, PurchaseInput input) async {
    final pack = product.packSizeG;
    final saved = await _db.transaction(() async {
      final notifId = await _db.nextNotifId();
      return _db
          .into(_db.purchases)
          .insertReturning(
            input._fields().copyWith(
              productId: Value(product.id),
              barcode: Value(product.barcode),
              productName: Value(product.name),
              category: Value(product.category),
              energyKcal: Value(perPack(product.energyKcal100g, pack)),
              sugars: Value(perPack(product.sugars100g, pack)),
              fat: Value(perPack(product.fat100g, pack)),
              satFat: Value(perPack(product.satFat100g, pack)),
              salt: Value(perPack(product.salt100g, pack)),
              protein: Value(perPack(product.protein100g, pack)),
              carbs: Value(perPack(product.carbs100g, pack)),
              fiber: Value(perPack(product.fiber100g, pack)),
              purchasedAt: Value(_now),
              updatedAt: Value(_now),
              notifId: Value(notifId),
            ),
          );
    });
    await safely(() => _reminders.schedule(saved));
    return saved;
  }

  /// Changes quantity, price and dates.
  Future<Purchase> updateDetails(String id, PurchaseInput input) =>
      _write(id, input._fields());

  Future<Purchase> markConsumed(String id, {bool consumed = true}) =>
      _write(id, PurchasesCompanion(consumedAt: Value(consumed ? _now : null)));

  Future<Purchase> softDelete(String id) =>
      _write(id, PurchasesCompanion(deletedAt: Value(_now)));

  /// Undo for [softDelete].
  Future<Purchase> restore(String id) =>
      _write(id, const PurchasesCompanion(deletedAt: Value(null)));

  Future<Purchase> _write(String id, PurchasesCompanion changes) async {
    final rows =
        await (_db.update(_db.purchases)..where((p) => p.id.equals(id)))
            .writeReturning(changes.copyWith(updatedAt: Value(_now)));
    final p = rows.single;
    // Cancels both reminders, then schedules again only if the item still
    // has an upcoming date and isn't consumed or deleted.
    await safely(() => _reminders.schedule(p));
    return p;
  }

  /// All purchases that aren't deleted, newest first.
  Stream<List<Purchase>> watchAll() =>
      (_db.select(_db.purchases)
            ..where((p) => p.deletedAt.isNull())
            ..orderBy([(p) => OrderingTerm.desc(p.purchasedAt)]))
          .watch();

  Stream<Purchase?> watchOne(String id) => (_db.select(
    _db.purchases,
  )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).watchSingleOrNull();

  /// Purchases that may still need reminders.
  Future<List<Purchase>> withUpcomingExpiry() =>
      (_db.select(_db.purchases)..where(
            (p) =>
                p.deletedAt.isNull() &
                p.consumedAt.isNull() &
                p.expiryDate.isNotNull(),
          ))
          .get();
}

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => PurchaseRepository(
    ref.watch(databaseProvider),
    ref.watch(remindersProvider),
  ),
);

final purchasesProvider = StreamProvider<List<Purchase>>(
  (ref) => ref.watch(purchaseRepositoryProvider).watchAll(),
);
