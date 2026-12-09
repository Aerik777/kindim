import '../../core/db/enums.dart';

/// Maps Open Food Facts category tags (e.g. `en:instant-noodles`) to the
/// app's 8 categories (plans.md §7).
///
/// Groups are checked in this order, so a product tagged both "fats" and
/// "dairies" (butter, ghee) counts as Oils & fats, and a sweetened drink
/// counts as a beverage.
const _keywords = <ProductCategory, List<String>>{
  ProductCategory.oilsFats: ['oil', 'fat', 'ghee', 'margarine', 'butter'],
  ProductCategory.dairy: [
    'dair',
    'milk',
    'cheese',
    'yogurt',
    'yoghurt',
    'curd',
    'paneer',
    'cream',
  ],
  ProductCategory.instantFood: ['instant', 'noodle', 'ramen', 'soup', 'meal'],
  ProductCategory.beverages: [
    'beverage',
    'drink',
    'juice',
    'soda',
    'tea',
    'coffee',
    'water',
  ],
  ProductCategory.sweets: [
    'chocolate',
    'confection',
    'candies',
    'candy',
    'sweets',
    'dessert',
    'jam',
    'honey',
  ],
  ProductCategory.snacks: [
    'snack',
    'biscuit',
    'cookie',
    'chip',
    'crisp',
    'namkeen',
    'bhujia',
    'cracker',
    'cake',
    'nut',
  ],
  ProductCategory.grains: [
    'cereal',
    'grain',
    'rice',
    'flour',
    'atta',
    'bread',
    'pasta',
    'oat',
    'wheat',
    'lentil',
    'pulse',
    'legume',
    'dal',
    'maize',
    'corn',
  ],
};

ProductCategory mapOffCategory(List<String>? tags) {
  if (tags == null || tags.isEmpty) return ProductCategory.other;

  // "en:instant-noodles" -> ["instant", "noodles"]
  final words = [
    for (final tag in tags)
      ...tag.split(':').last.toLowerCase().split(RegExp('[-_ ]')),
  ];

  for (final MapEntry(key: category, value: keywords) in _keywords.entries) {
    for (final word in words) {
      if (keywords.any(word.startsWith)) return category;
    }
  }
  return ProductCategory.other;
}
