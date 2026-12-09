import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The one database for the whole app.
/// Tests replace it: `databaseProvider.overrideWithValue(AppDatabase(NativeDatabase.memory()))`.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
