import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../expiry/reminders.dart';
import '../purchases/purchase_repository.dart';
import 'settings_provider.dart';

/// Settings (plans.md §11 Day 16): BS/AD, "expiring soon" days, reminder time.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickReminderTime(BuildContext context, WidgetRef ref) async {
    final s = ref.read(settingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute),
    );
    if (picked == null) return;
    await ref
        .read(settingsProvider.notifier)
        .setReminderTime(picked.hour, picked.minute);
    // Move every scheduled reminder to the new time.
    final purchases = await ref
        .read(purchaseRepositoryProvider)
        .withUpcomingExpiry();
    await safely(() => ref.read(remindersProvider).rescheduleAll(purchases));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final example = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            title: const Text('Show dates in'),
            subtitle: Text('Today: ${formatDate(example, s.dateDisplay)}'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<DateDisplay>(
              segments: const [
                ButtonSegment(
                  value: DateDisplay.bs,
                  label: Text('Bikram Sambat (BS)'),
                ),
                ButtonSegment(value: DateDisplay.ad, label: Text('AD')),
              ],
              selected: {s.dateDisplay},
              onSelectionChanged: (v) => notifier.setDateDisplay(v.first),
            ),
          ),
          const Divider(height: 32),
          ListTile(
            title: const Text('"Expiring soon" starts'),
            subtitle: Text(
              '${s.expiringSoonDays} day${s.expiringSoonDays == 1 ? '' : 's'} '
              'before the date',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Fewer days',
                  onPressed: s.expiringSoonDays > 1
                      ? () =>
                            notifier.setExpiringSoonDays(s.expiringSoonDays - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  tooltip: 'More days',
                  onPressed: s.expiringSoonDays < 14
                      ? () =>
                            notifier.setExpiringSoonDays(s.expiringSoonDays + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          ListTile(
            title: const Text('Reminder time'),
            subtitle: Text(
              '${TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute).format(context)}, '
              '2 days before and on the expiry day',
            ),
            trailing: const Icon(Icons.schedule),
            onTap: () => _pickReminderTime(context, ref),
          ),
        ],
      ),
    );
  }
}
