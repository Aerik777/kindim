import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/product/off_mapper.dart';

import 'off_test_data.dart';

void main() {
  final now = DateTime.utc(2026, 12, 9);

  test('maps name, first brand, image, pack size and category', () {
    final row = productFromOff(
      offProduct(),
      barcode: '8901234567890',
      now: now,
    );

    expect(row.barcode.value, '8901234567890');
    expect(row.name.value, 'Wai Wai Chicken Noodles');
    expect(row.brand.value, 'CG Foods');
    expect(row.imageUrl.value, 'https://images.example.org/front.jpg');
    expect(row.packSizeG.value, 75);
    expect(row.category.value, ProductCategory.instantFood);
    expect(row.source.value, ProductSource.off);
    expect(row.fetchedAt.value, now);
  });

  test('reads nutrients per 100 g and converts mg to g', () {
    final row = productFromOff(offProduct(), barcode: '1', now: now);

    expect(row.energyKcal100g.value, 460);
    expect(row.sugars100g.value, 3.2);
    expect(row.satFat100g.value, 8.5);
    expect(row.salt100g.value, 2.4);
    expect(row.fiber100g.value, isNull); // not listed = unknown
  });

  test('falls back to input_sets and skips per-serving sets', () {
    final row = productFromOff(
      offProduct(
        nutrition: {
          'input_sets': [
            {
              'per': 'serving',
              'preparation': 'as_sold',
              'nutrients': {
                'sugars': {'unit': 'g', 'value': 99},
              },
            },
            {
              'per': '100g',
              'preparation': 'as_sold',
              'source': 'packaging',
              'nutrients': {
                'sugars': {'unit': 'g', 'value': 12},
              },
            },
          ],
        },
      ),
      barcode: '1',
      now: now,
    );

    expect(row.sugars100g.value, 12);
  });

  test('handles missing name, brand and nutrition', () {
    final row = productFromOff(
      offProduct(name: null, brands: null, nutrition: null),
      barcode: '1',
      now: now,
    );

    expect(row.name.value, 'Unknown product');
    expect(row.brand.value, isNull);
    expect(row.sugars100g.value, isNull);
  });
}
