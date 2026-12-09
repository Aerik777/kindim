import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/product/category_mapper.dart';

void main() {
  void expectCategory(List<String>? tags, ProductCategory expected) =>
      expect(mapOffCategory(tags), expected, reason: '$tags');

  test('maps common Open Food Facts tags to the 8 app categories', () {
    expectCategory([
      'en:meals',
      'en:instant-noodles',
    ], ProductCategory.instantFood);
    expectCategory(['en:dairies', 'en:milks'], ProductCategory.dairy);
    expectCategory([
      'en:fats',
      'en:clarified-butters',
    ], ProductCategory.oilsFats);
    expectCategory([
      'en:vegetable-oils',
      'en:mustard-oils',
    ], ProductCategory.oilsFats);
    expectCategory([
      'en:snacks',
      'en:sweet-snacks',
      'en:biscuits',
    ], ProductCategory.snacks);
    expectCategory(['en:salty-snacks', 'en:chips'], ProductCategory.snacks);
    expectCategory([
      'en:chocolates',
      'en:dark-chocolates',
    ], ProductCategory.sweets);
    expectCategory([
      'en:beverages',
      'en:fruit-juices',
    ], ProductCategory.beverages);
    expectCategory([
      'en:beverages',
      'en:sweetened-beverages',
    ], ProductCategory.beverages);
    expectCategory([
      'en:cereals-and-potatoes',
      'en:flours',
    ], ProductCategory.grains);
    expectCategory([
      'en:plant-based-foods',
      'en:rices',
    ], ProductCategory.grains);
  });

  test('butter and ghee count as oils & fats, not dairy', () {
    expectCategory([
      'en:dairies',
      'en:fats',
      'en:butters',
    ], ProductCategory.oilsFats);
  });

  test('ignores the language prefix', () {
    expectCategory(['fr:biscuits'], ProductCategory.snacks);
  });

  test('unknown or missing tags become Other', () {
    expectCategory(null, ProductCategory.other);
    expectCategory([], ProductCategory.other);
    expectCategory(['en:spices'], ProductCategory.other);
  });
}
