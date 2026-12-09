import '../../core/db/enums.dart';

extension ProductCategoryLabel on ProductCategory {
  String get label => switch (this) {
    ProductCategory.snacks => 'Snacks',
    ProductCategory.beverages => 'Beverages',
    ProductCategory.dairy => 'Dairy',
    ProductCategory.grains => 'Grains',
    ProductCategory.instantFood => 'Instant food',
    ProductCategory.sweets => 'Sweets',
    ProductCategory.oilsFats => 'Oils & fats',
    ProductCategory.other => 'Other',
  };
}
