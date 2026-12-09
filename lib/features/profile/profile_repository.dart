import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/database_provider.dart';
import 'limits_calculator.dart';

/// The single health profile row (plans.md §7).
class ProfileRepository {
  ProfileRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  SimpleSelectStatement<$HealthProfileTable, HealthProfileData> _active() =>
      _db.select(_db.healthProfile)
        ..where((p) => p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.desc(p.updatedAt)])
        ..limit(1);

  Stream<HealthProfileData?> watch() => _active().watchSingleOrNull();

  Future<HealthProfileData?> get() => _active().getSingleOrNull();

  /// Updates the profile, or creates it the first time.
  Future<HealthProfileData> save(HealthProfileCompanion data) {
    final now = _clock().toUtc();
    final row = data.copyWith(updatedAt: Value(now));
    return _db.transaction(() async {
      final existing = await get();
      if (existing == null) {
        return _db.into(_db.healthProfile).insertReturning(row);
      }
      final updated = await (_db.update(
        _db.healthProfile,
      )..where((p) => p.id.equals(existing.id))).writeReturning(row);
      return updated.single;
    });
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);

final profileProvider = StreamProvider<HealthProfileData?>(
  (ref) => ref.watch(profileRepositoryProvider).watch(),
);

/// The user's daily limits, or null without a profile.
final dailyLimitsProvider = Provider<DailyLimits?>((ref) {
  final profile = ref.watch(profileProvider).value;
  if (profile == null) return null;
  return const LimitsCalculator().calculate(
    profile,
    currentYear: DateTime.now().year,
  );
});
