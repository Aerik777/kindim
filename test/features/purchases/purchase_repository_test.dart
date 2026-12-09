import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/purchases/purchase_repository.dart';

import '../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late FakeReminders reminders;
  late PurchaseRepository repo;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    reminders = FakeReminders();
    now = DateTime.utc(2026, 12, 9, 10);
    repo = PurchaseRepository(db, reminders, clock: () => now);
  });
  tearDown(() => db.close());

  test('adding copies name, category and per-pack nutrition', () async {
    final product = await insertProduct(db); // 75 g pack
    final p = await repo.addFromProduct(
      product,
      PurchaseInput(
        quantity: 2,
        priceNpr: 50,
        expiryDate: DateTime.utc(2027, 3, 1),
        expirySource: ExpirySource.manual,
      ),
    );

    expect(p.productId, product.id);
    expect(p.productName, 'Wai Wai Noodles');
    expect(p.category, ProductCategory.instantFood);
    expect(p.energyKcal, closeTo(345, 1e-9)); // 460 × 0.75
    expect(p.salt, closeTo(1.8, 1e-9)); // 2.4 × 0.75
    expect(p.fiber, isNull); // unknown stays unknown
    expect(p.quantity, 2);
    expect(p.priceNpr, 50);
    expect(p.purchasedAt, now);
    expect(p.notifId, 1);
    expect(reminders.scheduled, [p.id]);
  });

  test('unknown pack size means unknown per-pack nutrition', () async {
    final product = await insertProduct(db, packSizeG: null);
    final p = await repo.addFromProduct(product, const PurchaseInput());
    expect(p.energyKcal, isNull);
    expect(p.sugars, isNull);
  });

  test('each purchase gets the next notif_id', () async {
    final product = await insertProduct(db);
    final a = await repo.addFromProduct(product, const PurchaseInput());
    final b = await repo.addFromProduct(product, const PurchaseInput());
    expect([a.notifId, b.notifId], [1, 2]);
  });

  test(
    'edit, consume, delete and restore update the row and reminders',
    () async {
      final product = await insertProduct(db);
      final p = await repo.addFromProduct(product, const PurchaseInput());

      now = now.add(const Duration(hours: 1));
      final edited = await repo.updateDetails(
        p.id,
        PurchaseInput(
          quantity: 3,
          expiryDate: DateTime.utc(2027, 1, 1),
          expiryKind: ExpiryKind.bestBefore,
          expirySource: ExpirySource.ocr,
        ),
      );
      expect(edited.quantity, 3);
      expect(edited.expiryKind, ExpiryKind.bestBefore);
      expect(edited.updatedAt, now);

      final consumed = await repo.markConsumed(p.id);
      expect(consumed.consumedAt, now);
      final back = await repo.markConsumed(p.id, consumed: false);
      expect(back.consumedAt, isNull);

      await repo.softDelete(p.id);
      expect(await repo.watchAll().first, isEmpty);
      final row = await db.select(db.purchases).getSingle();
      expect(row.deletedAt, now, reason: 'soft delete keeps the row');

      await repo.restore(p.id);
      expect(await repo.watchAll().first, hasLength(1));

      // add + 5 changes, each reschedules (schedule() cancels first).
      expect(reminders.scheduled, hasLength(6));
    },
  );

  test('expirySource is cleared when there is no date', () async {
    final product = await insertProduct(db);
    final p = await repo.addFromProduct(
      product,
      const PurchaseInput(expirySource: ExpirySource.ocr),
    );
    expect(p.expirySource, isNull);
  });

  test('withUpcomingExpiry skips consumed, deleted and undated', () async {
    final product = await insertProduct(db);
    final date = PurchaseInput(expiryDate: DateTime.utc(2027, 1, 1));
    final keep = await repo.addFromProduct(product, date);
    final eaten = await repo.addFromProduct(product, date);
    final gone = await repo.addFromProduct(product, date);
    await repo.addFromProduct(product, const PurchaseInput());
    await repo.markConsumed(eaten.id);
    await repo.softDelete(gone.id);

    final list = await repo.withUpcomingExpiry();
    expect(list.map((p) => p.id), [keep.id]);
  });

  test('watchAll lists newest first', () async {
    final product = await insertProduct(db);
    final first = await repo.addFromProduct(product, const PurchaseInput());
    now = now.add(const Duration(days: 1));
    final second = await repo.addFromProduct(product, const PurchaseInput());
    final list = await repo.watchAll().first;
    expect(list.map((p) => p.id), [second.id, first.id]);
  });
}
