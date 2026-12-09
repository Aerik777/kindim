import 'package:openfoodfacts/openfoodfacts.dart' as off;

/// Fetches products from Open Food Facts.
///
/// Wrapped in a class so tests can replace it with a fake (mocktail).
class OffProductSource {
  const OffProductSource({this.timeout = const Duration(seconds: 10)});

  final Duration timeout;

  static const _fields = [
    off.ProductField.BARCODE,
    off.ProductField.NAME,
    off.ProductField.BRANDS,
    off.ProductField.IMAGE_FRONT_URL,
    off.ProductField.QUANTITY,
    off.ProductField.PACKAGING_QUANTITY,
    off.ProductField.NUTRITION,
    off.ProductField.CATEGORIES_TAGS,
  ];

  /// The product, or null if Open Food Facts doesn't know this barcode.
  /// Throws if the request fails (offline, timeout, server error).
  Future<off.Product?> fetch(String barcode) async {
    final result = await off.OpenFoodAPIClient.getProductV3(
      off.ProductQueryConfiguration(
        barcode,
        version: off.ProductQueryVersion.latestVersion,
        language: off.OpenFoodFactsLanguage.ENGLISH,
        country: off.OpenFoodFactsCountry.NEPAL,
        fields: _fields,
      ),
    ).timeout(timeout);

    final found =
        result.status == off.ProductResultV3.statusSuccess ||
        result.status == off.ProductResultV3.statusWarning;
    return found ? result.product : null;
  }
}
