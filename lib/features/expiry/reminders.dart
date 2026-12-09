import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/dates/bs_ad.dart';
import '../../core/db/app_database.dart';
import '../settings/settings_provider.dart';

/// One reminder to show.
class ReminderSlot {
  const ReminderSlot(this.id, this.when, this.title, this.body);

  final int id;
  final tz.TZDateTime when;
  final String title;
  final String body;
}

/// The two reminders for a purchase (plans.md §8.4): ID notifId*2 two days
/// before at the reminder time, ID notifId*2+1 on the day. Only those still
/// in the future are returned.
List<ReminderSlot> reminderSlots(
  Purchase p, {
  required int hour,
  required int minute,
  required tz.TZDateTime now,
  required tz.Location location,
}) {
  final expiry = p.expiryDate;
  if (expiry == null || p.consumedAt != null || p.deletedAt != null) {
    return const [];
  }
  final d = asDate(expiry);
  tz.TZDateTime at(DateTime day) =>
      tz.TZDateTime(location, day.year, day.month, day.day, hour, minute);

  final slots = [
    ReminderSlot(
      p.notifId * 2,
      at(d.subtract(const Duration(days: 2))),
      '${p.productName} expires in 2 days',
      'Use it soon so it doesn\'t go to waste.',
    ),
    ReminderSlot(
      p.notifId * 2 + 1,
      at(d),
      '${p.productName} expires today',
      'Check it before eating.',
    ),
  ];
  return [
    for (final s in slots)
      if (s.when.isAfter(now)) s,
  ];
}

/// Schedules expiry reminders. Tests replace it with a fake.
abstract class Reminders {
  Future<void> init();

  /// Cancels this purchase's reminders and schedules them again.
  Future<void> schedule(Purchase p);

  Future<void> cancel(int notifId);

  /// On app start, as a safety net (plans.md §8.4).
  Future<void> rescheduleAll(Iterable<Purchase> purchases);

  /// Asks for permission to post notifications (Android 13+).
  Future<bool> requestPermission();

  /// Null when unknown, e.g. on platforms without notifications.
  Future<bool?> areEnabled();
}

class LocalNotificationReminders implements Reminders {
  LocalNotificationReminders(this._settings);

  final AppSettings Function() _settings;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  late tz.Location _kathmandu;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'expiry_reminders',
      'Expiry reminders',
      channelDescription: 'Reminders before food expires',
      importance: Importance.defaultImportance,
    ),
  );

  @override
  Future<void> init() => _ready ??= _init();

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    _kathmandu = tz.getLocation('Asia/Kathmandu');
    tz.setLocalLocation(_kathmandu);
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> schedule(Purchase p) async {
    await init();
    await cancel(p.notifId);
    final s = _settings();
    final slots = reminderSlots(
      p,
      hour: s.reminderHour,
      minute: s.reminderMinute,
      now: tz.TZDateTime.now(_kathmandu),
      location: _kathmandu,
    );
    for (final slot in slots) {
      await _plugin.zonedSchedule(
        id: slot.id,
        scheduledDate: slot.when,
        notificationDetails: _details,
        // Inexact: no exact-alarm permission needed (plans.md §8.4).
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: slot.title,
        body: slot.body,
      );
    }
  }

  @override
  Future<void> cancel(int notifId) async {
    await init();
    await _plugin.cancel(id: notifId * 2);
    await _plugin.cancel(id: notifId * 2 + 1);
  }

  @override
  Future<void> rescheduleAll(Iterable<Purchase> purchases) async {
    await init();
    await _plugin.cancelAll();
    for (final p in purchases) {
      await schedule(p);
    }
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<bool?> areEnabled() async {
    await init();
    return _android?.areNotificationsEnabled();
  }
}

final remindersProvider = Provider<Reminders>(
  (ref) => LocalNotificationReminders(() => ref.read(settingsProvider)),
);

/// Runs a reminder call without ever breaking the caller: reminders are a
/// helper, and saving a purchase must not fail because of them.
Future<void> safely(Future<void> Function() action) async {
  try {
    await action();
  } catch (e, s) {
    debugPrint('Reminder error: $e\n$s');
  }
}

/// Whether reminders can be shown. Null when it can't be checked.
final notificationsEnabledProvider = FutureProvider<bool?>((ref) async {
  try {
    return await ref.watch(remindersProvider).areEnabled();
  } catch (_) {
    return null;
  }
});

/// Asks for notification permission the first time the user adds an expiry
/// date (plans.md §8.4). Later calls do nothing.
Future<void> askForRemindersOnce(WidgetRef ref) async {
  const key = 'notification_permission_asked';
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(key) ?? false) return;
  await prefs.setBool(key, true);
  await safely(() => ref.read(remindersProvider).requestPermission());
  ref.invalidate(notificationsEnabledProvider);
}
