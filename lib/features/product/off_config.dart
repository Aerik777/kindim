import 'package:openfoodfacts/openfoodfacts.dart' as off;

/// Global Open Food Facts settings (plans.md §8.1). Call once before runApp.
///
/// OFF asks every app to identify itself with a user agent.
void configureOpenFoodFacts() {
  off.OpenFoodAPIConfiguration.userAgent = off.UserAgent(
    name: 'Kindim',
    version: '1.0.0',
    url: 'https://github.com/Aerik777/kindim',
  );
  off.OpenFoodAPIConfiguration.globalCountry = off.OpenFoodFactsCountry.NEPAL;
  off.OpenFoodAPIConfiguration.globalLanguages = const [
    off.OpenFoodFactsLanguage.ENGLISH,
  ];
}
