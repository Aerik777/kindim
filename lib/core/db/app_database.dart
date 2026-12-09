import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'converters.dart';
import 'enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Products, Purchases, HealthProfile, SyncState])
class AppDatabase extends _$AppDatabase {
  /// Pass an executor in tests, e.g. `AppDatabase(NativeDatabase.memory())`.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'kindim'));

  /// Bump this and add a migration step whenever the tables change.
  /// Never wipe user data (plans.md §9).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());

  /// Next local notification number for a new purchase (plans.md §8.4).
  Future<int> nextNotifId() async {
    final maxId = purchases.notifId.max();
    final row = await (selectOnly(purchases)..addColumns([maxId])).getSingle();
    return (row.read(maxId) ?? 0) + 1;
  }
}
