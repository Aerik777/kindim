import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  ProductsCompanion product(
    String barcode, {
    String name = 'Wai Wai Noodles',
  }) => ProductsCompanion.insert(
    barcode: Value(barcode),
    name: name,
    category: ProductCategory.instantFood,
    source: ProductSource.off,
    sugars100g: const Value(3.2),
  );

  Future<void> softDeleteProduct(String id) =>
      (db.update(db.products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );

  Future<List<Product>> activeProducts() =>
      (db.select(db.products)..where((p) => p.deletedAt.isNull())).get();

  group('products', () {
    test('insert gives a UUID id and reads back the values', () async {
      await db.into(db.products).insert(product('8901234567890'));

      final rows = await db.select(db.products).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, hasLength(36));
      expect(rows.single.name, 'Wai Wai Noodles');
      expect(rows.single.category, ProductCategory.instantFood);
      expect(rows.single.sugars100g, 3.2);
      expect(rows.single.salt100g, isNull);
      expect(rows.single.deletedAt, isNull);
    });

    test('soft delete hides the row but keeps it in the table', () async {
      await db.into(db.products).insert(product('8901234567890'));
      final id = (await db.select(db.products).getSingle()).id;

      await softDeleteProduct(id);

      expect(await activeProducts(), isEmpty);
      expect(await db.select(db.products).get(), hasLength(1));
    });

    test('barcode is unique among active rows only', () async {
      await db.into(db.products).insert(product('8901234567890'));

      expect(
        () =>
            db.into(db.products).insert(product('8901234567890', name: 'Copy')),
        throwsA(isA<SqliteException>()),
      );

      final id = (await db.select(db.products).getSingle()).id;
      await softDeleteProduct(id);

      await db
          .into(db.products)
          .insert(product('8901234567890', name: 'Again'));
      expect((await activeProducts()).single.name, 'Again');
    });
  });

  group('purchases', () {
    Future<void> addPurchase(String name) async => db
        .into(db.purchases)
        .insert(
          PurchasesCompanion.insert(
            productName: name,
            category: ProductCategory.dairy,
            purchasedAt: DateTime.utc(2026, 12, 8, 10, 30),
            expiryDate: Value(DateTime.utc(2026, 12, 10)),
            expiryKind: const Value(ExpiryKind.bestBefore),
            expirySource: const Value(ExpirySource.manual),
            notifId: await db.nextNotifId(),
          ),
        );

    test('insert and read back, with enums and UTC dates', () async {
      await addPurchase('DDC Milk');

      final p = await db.select(db.purchases).getSingle();
      expect(p.productName, 'DDC Milk');
      expect(p.quantity, 1);
      expect(p.expiryKind, ExpiryKind.bestBefore);
      expect(p.expirySource, ExpirySource.manual);
      expect(p.purchasedAt, DateTime.utc(2026, 12, 8, 10, 30));
      expect(p.purchasedAt.isUtc, isTrue);
      expect(p.updatedAt.isUtc, isTrue);
    });

    test('nextNotifId counts up and stays unique', () async {
      expect(await db.nextNotifId(), 1);
      await addPurchase('A');
      await addPurchase('B');

      final ids = (await db.select(db.purchases).get()).map((p) => p.notifId);
      expect(ids, [1, 2]);
      expect(await db.nextNotifId(), 3);
    });

    test('soft delete', () async {
      await addPurchase('DDC Milk');
      final id = (await db.select(db.purchases).getSingle()).id;

      await (db.update(db.purchases)..where((p) => p.id.equals(id))).write(
        PurchasesCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );

      final active = await (db.select(
        db.purchases,
      )..where((p) => p.deletedAt.isNull())).get();
      expect(active, isEmpty);
    });
  });

  group('health profile', () {
    test('conditions list round-trips through JSON', () async {
      await db
          .into(db.healthProfile)
          .insert(
            HealthProfileCompanion.insert(
              birthYear: 1998,
              sex: Sex.female,
              heightCm: 158,
              weightKg: 55,
              activityLevel: ActivityLevel.light,
              conditions: const Value([
                HealthCondition.diabetes,
                HealthCondition.hypertension,
              ]),
            ),
          );

      final p = await db.select(db.healthProfile).getSingle();
      expect(p.householdSize, 1);
      expect(p.conditions, [
        HealthCondition.diabetes,
        HealthCondition.hypertension,
      ]);
    });

    test('conditions default to an empty list', () async {
      await db
          .into(db.healthProfile)
          .insert(
            HealthProfileCompanion.insert(
              birthYear: 1990,
              sex: Sex.male,
              heightCm: 170,
              weightKg: 70,
              activityLevel: ActivityLevel.moderate,
            ),
          );

      expect(
        (await db.select(db.healthProfile).getSingle()).conditions,
        isEmpty,
      );
    });
  });

  group('sync state', () {
    test('stores push time and pull cursor per table', () async {
      final cursor = DateTime.utc(2026, 12, 8, 12);
      await db
          .into(db.syncState)
          .insert(
            SyncStateCompanion.insert(
              syncedTable: 'purchases',
              lastPullCursor: Value(cursor),
            ),
          );

      final row = await db.select(db.syncState).getSingle();
      expect(row.syncedTable, 'purchases');
      expect(row.lastPushAt, isNull);
      expect(row.lastPullCursor, cursor);
    });
  });
}
