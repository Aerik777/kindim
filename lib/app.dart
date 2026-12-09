import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/expiry/reminders.dart';
import 'features/purchases/purchase_repository.dart';

/// On app start, schedule every reminder again from the database, as a
/// safety net after updates or restores (plans.md §8.4).
final reminderStartupProvider = FutureProvider<void>((ref) async {
  final reminders = ref.read(remindersProvider);
  await safely(() async {
    await reminders.init();
    final purchases = await ref
        .read(purchaseRepositoryProvider)
        .withUpcomingExpiry();
    await reminders.rescheduleAll(purchases);
  });
});

class KindimApp extends ConsumerWidget {
  const KindimApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderStartupProvider);
    return MaterialApp.router(
      title: 'Kindim',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
