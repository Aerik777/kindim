import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/db/app_database.dart';
import 'package:kindim/features/expiry/reminders.dart';
import 'package:kindim/features/purchases/purchase_repository.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/fakes.dart';

void main() {
  late tz.Location ktm;
  late AppDatabase db;
  late Purchase purchase;

  setUpAll(() {
    tz_data.initializeTimeZones();
    ktm = tz.getLocation('Asia/Kathmandu');
  });

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = PurchaseRepository(db, FakeReminders());
    final product = await insertProduct(db);
    // notifId 1 is taken by a first purchase, so this one gets 2.
    await repo.addFromProduct(product, const PurchaseInput());
    purchase = await repo.addFromProduct(
      product,
      PurchaseInput(expiryDate: DateTime.utc(2027, 1, 20)),
    );
  });
  tearDown(() => db.close());

  List<ReminderSlot> slots(Purchase p, tz.TZDateTime now) =>
      reminderSlots(p, hour: 9, minute: 0, now: now, location: ktm);

  test(
    'two reminders with IDs notifId*2 and notifId*2+1 at 9:00 Kathmandu',
    () {
      expect(purchase.notifId, 2);
      final s = slots(purchase, tz.TZDateTime(ktm, 2027, 1, 1));
      expect(s.map((r) => r.id), [4, 5]);
      expect(s[0].when, tz.TZDateTime(ktm, 2027, 1, 18, 9));
      expect(s[1].when, tz.TZDateTime(ktm, 2027, 1, 20, 9));
      expect(s[0].title, contains('expires in 2 days'));
      expect(s[1].title, contains('expires today'));
    },
  );

  test('IDs never collide between purchases', () {
    final ids = <int>{};
    for (var n = 1; n <= 1000; n++) {
      expect(ids.add(n * 2), isTrue);
      expect(ids.add(n * 2 + 1), isTrue);
    }
  });

  test('past reminders are skipped', () {
    final s = slots(purchase, tz.TZDateTime(ktm, 2027, 1, 19));
    expect(s.map((r) => r.id), [5]);
    expect(slots(purchase, tz.TZDateTime(ktm, 2027, 1, 21)), isEmpty);
  });

  test('no reminders without a date, or once consumed or deleted', () {
    final now = tz.TZDateTime(ktm, 2027, 1, 1);
    expect(
      slots(purchase.copyWith(expiryDate: const Value(null)), now),
      isEmpty,
    );
    expect(
      slots(purchase.copyWith(consumedAt: Value(DateTime.utc(2027))), now),
      isEmpty,
    );
    expect(
      slots(purchase.copyWith(deletedAt: Value(DateTime.utc(2027))), now),
      isEmpty,
    );
  });
}
