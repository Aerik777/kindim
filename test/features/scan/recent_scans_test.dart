import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/database_provider.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/product/product_repository.dart';
import 'package:kindim/features/scan/recent_scans.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> addProduct(String barcode, String name) => container
      .read(productRepositoryProvider)
      .saveCustom(
        barcode,
        ProductsCompanion(
          name: Value(name),
          category: const Value(ProductCategory.snacks),
        ),
      );

  Future<List<String>> names() async => [
    for (final s in await container.read(recentScansProvider.future))
      s.product.name,
  ];

  test('newest first, without duplicates', () async {
    await addProduct('96385074', 'Biscuits');
    await addProduct('4006381333931', 'Noodles');
    final recent = container.read(recentScansProvider.notifier);

    await recent.record('96385074');
    await recent.record('4006381333931');
    await recent.record('96385074');

    expect(await names(), ['Biscuits', 'Noodles']);
  });

  test('keeps at most 10', () async {
    final recent = container.read(recentScansProvider.notifier);
    for (var i = 0; i < 12; i++) {
      await addProduct('code$i', 'Product $i');
      await recent.record('code$i');
    }

    final list = await names();
    expect(list, hasLength(10));
    expect(list.first, 'Product 11');
    expect(list.last, 'Product 2');
  });

  test('skips products that no longer exist', () async {
    await container.read(recentScansProvider.notifier).record('unknown');

    expect(await names(), isEmpty);
  });
}
