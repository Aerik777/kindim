import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which calendar dates are shown in (plans.md §7: stored in AD, shown in either).
enum DateDisplay { ad, bs }

/// User preferences kept on this phone (plans.md §5: shared_preferences).
class AppSettings {
  const AppSettings({
    this.dateDisplay = DateDisplay.bs,
    this.expiringSoonDays = 3,
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  final DateDisplay dateDisplay;

  /// An item is "Expiring soon" this many days before its date (plans.md §8.3).
  final int expiringSoonDays;

  /// Time of day for expiry reminders (plans.md §8.4: 9:00 by default).
  final int reminderHour;
  final int reminderMinute;

  AppSettings copyWith({
    DateDisplay? dateDisplay,
    int? expiringSoonDays,
    int? reminderHour,
    int? reminderMinute,
  }) => AppSettings(
    dateDisplay: dateDisplay ?? this.dateDisplay,
    expiringSoonDays: expiringSoonDays ?? this.expiringSoonDays,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );
}

/// Loaded once in main() and passed in with an override, so settings can be
/// read without waiting.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider'),
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _dateKey = 'date_display';
  static const _soonKey = 'expiring_soon_days';
  static const _hourKey = 'reminder_hour';
  static const _minuteKey = 'reminder_minute';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    const d = AppSettings();
    final date = _prefs.getString(_dateKey);
    return AppSettings(
      dateDisplay: DateDisplay.values.asNameMap()[date] ?? d.dateDisplay,
      expiringSoonDays: _prefs.getInt(_soonKey) ?? d.expiringSoonDays,
      reminderHour: _prefs.getInt(_hourKey) ?? d.reminderHour,
      reminderMinute: _prefs.getInt(_minuteKey) ?? d.reminderMinute,
    );
  }

  Future<void> setDateDisplay(DateDisplay value) async {
    state = state.copyWith(dateDisplay: value);
    await _prefs.setString(_dateKey, value.name);
  }

  Future<void> setExpiringSoonDays(int days) async {
    state = state.copyWith(expiringSoonDays: days);
    await _prefs.setInt(_soonKey, days);
  }

  Future<void> setReminderTime(int hour, int minute) async {
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
    await _prefs.setInt(_hourKey, hour);
    await _prefs.setInt(_minuteKey, minute);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
