import 'package:openfoodfacts/openfoodfacts.dart' as off;

/// A product in the Open Food Facts API v3.5 shape.
off.Product offProduct({
  String? name = 'Wai Wai Chicken Noodles',
  String? brands = 'CG Foods, Chaudhary Group',
  Map<String, dynamic>? nutrition = sampleNutrition,
}) => off.Product.fromJson({
  'product_name': ?name,
  'brands': ?brands,
  'image_front_url': 'https://images.example.org/front.jpg',
  'product_quantity': 75,
  'categories_tags': ['en:meals', 'en:instant-noodles'],
  'nutrition': ?nutrition,
});

const sampleNutrition = <String, dynamic>{
  'aggregated_set': {
    'per': '100g',
    'preparation': 'as_sold',
    'nutrients': {
      'energy-kcal': {'unit': 'kcal', 'value': 460},
      'sugars': {'unit': 'g', 'value': 3.2},
      'fat': {'unit': 'g', 'value': 18},
      'saturated-fat': {'unit': 'g', 'value': 8.5},
      'salt': {'unit': 'mg', 'value': 2400},
      'proteins': {'unit': 'g', 'value': 9},
      'carbohydrates': {'unit': 'g', 'value': 64},
    },
  },
};
