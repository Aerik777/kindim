import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'converters.dart';
import 'enums.dart';

const _uuid = Uuid();

/// New random row id. Public because Drift copies it into the generated code.
String newId() => _uuid.v4();

/// Columns every synced table has (plans.md §7):
/// a UUID id, when it was last changed, and when it was soft-deleted.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Open Food Facts cache + products the user added by hand.
/// A barcode is unique only among rows that aren't deleted.
@TableIndex.sql(
  'CREATE UNIQUE INDEX products_barcode_active '
  'ON products (barcode) WHERE deleted_at IS NULL',
)
class Products extends Table with SyncColumns {
  TextColumn get barcode => text().nullable()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get category => textEnum<ProductCategory>()();
  RealColumn get packSizeG => real().nullable()();

  // Nutrition per 100 g. null = unknown.
  RealColumn get energyKcal100g => real().nullable()();
  RealColumn get sugars100g => real().nullable()();
  RealColumn get fat100g => real().nullable()();
  RealColumn get satFat100g => real().nullable()();
  RealColumn get salt100g => real().nullable()();
  RealColumn get protein100g => real().nullable()();
  RealColumn get carbs100g => real().nullable()();
  RealColumn get fiber100g => real().nullable()();

  TextColumn get source => textEnum<ProductSource>()();
  DateTimeColumn get fetchedAt => dateTime().nullable()();
}

/// What the user bought. Product details are copied at purchase time,
/// so insights never depend on the product cache.
class Purchases extends Table with SyncColumns {
  /// No foreign key: the product may not exist on another synced device.
  TextColumn get productId => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get productName => text()();
  TextColumn get category => textEnum<ProductCategory>()();

  // Nutrition snapshot per pack. null = unknown.
  RealColumn get energyKcal => real().nullable()();
  RealColumn get sugars => real().nullable()();
  RealColumn get fat => real().nullable()();
  RealColumn get satFat => real().nullable()();
  RealColumn get salt => real().nullable()();
  RealColumn get protein => real().nullable()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fiber => real().nullable()();

  IntColumn get quantity => integer().withDefault(const Constant(1))();
  RealColumn get priceNpr => real().nullable()();
  DateTimeColumn get purchasedAt => dateTime()();
  DateTimeColumn get mfgDate => dateTime().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get expiryKind =>
      textEnum<ExpiryKind>().withDefault(const Constant('expiry'))();
  TextColumn get expirySource => textEnum<ExpirySource>().nullable()();
  DateTimeColumn get consumedAt => dateTime().nullable()();

  /// Local only, never synced. Notification IDs are notifId*2 and notifId*2+1
  /// (plans.md §8.4). Use AppDatabase.nextNotifId() when inserting.
  IntColumn get notifId => integer().unique()();
}

/// The user's health profile (one row).
class HealthProfile extends Table with SyncColumns {
  IntColumn get birthYear => integer()();
  TextColumn get sex => textEnum<Sex>()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  TextColumn get activityLevel => textEnum<ActivityLevel>()();
  IntColumn get householdSize => integer().withDefault(const Constant(1))();
  TextColumn get conditions => text()
      .map(const ConditionsConverter())
      .withDefault(const Constant('[]'))();
}

/// Local only, not synced: sync progress per table (plans.md §8.8).
@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get syncedTable => text().named('table_name')();

  /// Device clock: local rows changed after this still need pushing.
  DateTimeColumn get lastPushAt => dateTime().nullable()();

  /// Server clock: the highest server_updated_at already pulled.
  DateTimeColumn get lastPullCursor => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {syncedTable};
}
