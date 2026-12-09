import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/product/off_product_source.dart';
import 'package:kindim/features/product/product_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'off_test_data.dart';

class MockOffProductSource extends Mock implements OffProductSource {}

void main() {
  const code = '8901234567890';
  late AppDatabase db;
  late MockOffProductSource off;
  late DateTime now;
  late ProductRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    off = MockOffProductSource();
    now = DateTime.utc(2026, 12, 9, 10);
    repo = ProductRepository(db, off, clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<Product>> allRows() => db.select(db.products).get();

  Future<void> cache({
    required DateTime fetchedAt,
    String name = 'Old name',
    ProductSource source = ProductSource.off,
    DateTime? deletedAt,
  }) => db
      .into(db.products)
      .insert(
        ProductsCompanion.insert(
          barcode: const Value(code),
          name: name,
          category: ProductCategory.instantFood,
          source: source,
          fetchedAt: Value(fetchedAt),
          deletedAt: Value(deletedAt),
        ),
      );

  test('uses a fresh cached product without calling Open Food Facts', () async {
    await cache(fetchedAt: now.subtract(const Duration(days: 29)));

    final result = await repo.getByBarcode(code);

    expect(result, isA<ProductFound>());
    expect((result as ProductFound).product.name, 'Old name');
    verifyNever(() => off.fetch(any()));
  });

  test(
    'fetches an unknown barcode from Open Food Facts and caches it',
    () async {
      when(() => off.fetch(code)).thenAnswer((_) async => offProduct());

      final first = await repo.getByBarcode(code) as ProductFound;
      expect(first.product.name, 'Wai Wai Chicken Noodles');
      expect(first.product.fetchedAt, now);
      expect(first.mayBeOutdated, isFalse);

      // Second lookup comes from the cache.
      await repo.getByBarcode(code);
      verify(() => off.fetch(code)).called(1);
      expect(await allRows(), hasLength(1));
    },
  );

  test(
    'refreshes a cached product older than 30 days, keeping its id',
    () async {
      await cache(fetchedAt: now.subtract(const Duration(days: 31)));
      final oldId = (await allRows()).single.id;
      when(() => off.fetch(code)).thenAnswer((_) async => offProduct());

      final result = await repo.getByBarcode(code) as ProductFound;

      expect(result.product.name, 'Wai Wai Chicken Noodles');
      expect(result.product.id, oldId);
      expect(await allRows(), hasLength(1));
    },
  );

  test(
    'offline with an old cached copy returns it, marked as outdated',
    () async {
      await cache(fetchedAt: now.subtract(const Duration(days: 40)));
      when(() => off.fetch(code)).thenThrow(const SocketException('offline'));

      final result = await repo.getByBarcode(code) as ProductFound;

      expect(result.product.name, 'Old name');
      expect(result.mayBeOutdated, isTrue);
    },
  );

  test('offline with nothing cached is "not found, offline"', () async {
    when(() => off.fetch(code)).thenThrow(const SocketException('offline'));

    final result = await repo.getByBarcode(code);

    expect(result, isA<ProductNotFound>());
    expect((result as ProductNotFound).offline, isTrue);
  });

  test('unknown to Open Food Facts is "not found" and saves nothing', () async {
    when(() => off.fetch(code)).thenAnswer((_) async => null);

    final result = await repo.getByBarcode(code);

    expect(result, isA<ProductNotFound>());
    expect((result as ProductNotFound).offline, isFalse);
    expect(await allRows(), isEmpty);
  });

  test('products the user created are never replaced', () async {
    await cache(
      fetchedAt: now.subtract(const Duration(days: 400)),
      name: 'My homemade achar',
      source: ProductSource.custom,
    );

    final result = await repo.getByBarcode(code) as ProductFound;

    expect(result.product.name, 'My homemade achar');
    verifyNever(() => off.fetch(any()));
  });

  test('restores a soft-deleted row instead of adding a second one', () async {
    await cache(
      fetchedAt: now.subtract(const Duration(days: 100)),
      deletedAt: now.subtract(const Duration(days: 50)),
    );
    when(() => off.fetch(code)).thenAnswer((_) async => offProduct());

    final result = await repo.getByBarcode(code) as ProductFound;

    final rows = await allRows();
    expect(rows, hasLength(1));
    expect(rows.single.deletedAt, isNull);
    expect(result.product.id, rows.single.id);
  });

  group('saveCustom', () {
    ProductsCompanion form() => const ProductsCompanion(
      name: Value('Homemade achar'),
      category: Value(ProductCategory.other),
      sugars100g: Value(4),
    );

    test('saves the product as custom, with no fetch time', () async {
      final saved = await repo.saveCustom(code, form());

      expect(saved.barcode, code);
      expect(saved.name, 'Homemade achar');
      expect(saved.source, ProductSource.custom);
      expect(saved.fetchedAt, isNull);
      expect(saved.updatedAt, now);

      // Found from now on, without asking Open Food Facts.
      final lookup = await repo.getByBarcode(code) as ProductFound;
      expect(lookup.product.id, saved.id);
      verifyNever(() => off.fetch(any()));
    });

    test('restores a soft-deleted row with the same barcode', () async {
      await cache(
        fetchedAt: now.subtract(const Duration(days: 5)),
        deletedAt: now.subtract(const Duration(days: 1)),
      );
      final oldId = (await allRows()).single.id;

      final saved = await repo.saveCustom(code, form());

      expect(saved.id, oldId);
      expect(saved.deletedAt, isNull);
      expect(await allRows(), hasLength(1));
    });
  });

  test('activeByBarcodes skips deleted products', () async {
    await cache(fetchedAt: now, deletedAt: now);
    await repo.saveCustom(
      '96385074',
      const ProductsCompanion(
        name: Value('Biscuits'),
        category: Value(ProductCategory.snacks),
      ),
    );

    final found = await repo.activeByBarcodes([code, '96385074']);
    expect(found.keys, ['96385074']);
  });
}
