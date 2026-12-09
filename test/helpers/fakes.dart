import 'package:drift/drift.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/core/db/enums.dart';
import 'package:kindim/features/expiry/reminders.dart';

/// Records reminder calls instead of talking to the notification plugin.
class FakeReminders implements Reminders {
  final scheduled = <String>[];
  final cancelled = <int>[];
  bool enabled = true;
  int permissionRequests = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> schedule(Purchase p) async => scheduled.add(p.id);

  @override
  Future<void> cancel(int notifId) async => cancelled.add(notifId);

  @override
  Future<void> rescheduleAll(Iterable<Purchase> purchases) async =>
      scheduled.addAll(purchases.map((p) => p.id));

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return enabled;
  }

  @override
  Future<bool?> areEnabled() async => enabled;
}

/// A product with nutrition per 100 g, saved to [db].
Future<Product> insertProduct(
  AppDatabase db, {
  String name = 'Wai Wai Noodles',
  String barcode = '8901058000290',
  ProductCategory category = ProductCategory.instantFood,
  double? packSizeG = 75,
  double? energy = 460,
  double? sugars = 3.2,
  double? fat = 18,
  double? satFat = 8.5,
  double? salt = 2.4,
  double? protein = 9,
  double? carbs = 64,
  double? fiber,
}) => db
    .into(db.products)
    .insertReturning(
      ProductsCompanion.insert(
        barcode: Value(barcode),
        name: name,
        category: category,
        source: ProductSource.custom,
        packSizeG: Value(packSizeG),
        energyKcal100g: Value(energy),
        sugars100g: Value(sugars),
        fat100g: Value(fat),
        satFat100g: Value(satFat),
        salt100g: Value(salt),
        protein100g: Value(protein),
        carbs100g: Value(carbs),
        fiber100g: Value(fiber),
      ),
    );
