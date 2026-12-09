import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import '../expiry/reminders.dart';
import '../product/category_labels.dart';
import '../settings/settings_provider.dart';
import 'expiry_chip.dart';
import 'expiry_status.dart';
import 'purchase_repository.dart';
import 'purchase_sheet.dart';

/// The Purchases tab (plans.md §6.3): grouped by expiry status, filterable,
/// swipe to mark consumed or delete.
class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key});

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

enum _Group { expired, soon, safe, noDate, consumed }

extension on _Group {
  String get title => switch (this) {
    _Group.expired => 'Expired',
    _Group.soon => 'Expiring soon',
    _Group.safe => 'Safe',
    _Group.noDate => 'No date',
    _Group.consumed => 'Consumed',
  };
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen> {
  bool _showConsumed = false;
  ProductCategory? _category;

  Future<void> _consume(Purchase p, {required bool consumed}) async {
    final repo = ref.read(purchaseRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.markConsumed(p.id, consumed: consumed);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            consumed
                ? '${p.productName} marked as consumed'
                : '${p.productName} moved back to your list',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => repo.markConsumed(p.id, consumed: !consumed),
          ),
        ),
      );
  }

  Future<void> _delete(Purchase p) async {
    final repo = ref.read(purchaseRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.softDelete(p.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.productName} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => repo.restore(p.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final purchases = ref.watch(purchasesProvider);
    final settings = ref.watch(settingsProvider);
    final remindersOn = ref.watch(notificationsEnabledProvider).value;
    final today = todayDate();

    return Scaffold(
      appBar: AppBar(title: const Text('Purchases')),
      body: switch (purchases) {
        AsyncData(:final value) => _buildList(
          value,
          settings,
          today,
          remindersOn,
        ),
        AsyncError() => const Center(
          child: Text("Couldn't load your purchases."),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildList(
    List<Purchase> all,
    AppSettings settings,
    DateTime today,
    bool? remindersOn,
  ) {
    if (all.isEmpty) {
      return const _Empty();
    }

    ExpiryStatus statusOf(Purchase p) => expiryStatus(
      expiryDate: p.expiryDate,
      kind: p.expiryKind,
      today: today,
      soonDays: settings.expiringSoonDays,
    );

    final groups = {for (final g in _Group.values) g: <Purchase>[]};
    final categories = <ProductCategory>{};
    for (final p in all) {
      categories.add(p.category);
      if (_category != null && p.category != _category) continue;
      if (p.consumedAt != null) {
        if (_showConsumed) groups[_Group.consumed]!.add(p);
        continue;
      }
      groups[switch (statusOf(p)) {
            ExpiryStatus.expired ||
            ExpiryStatus.pastBestBefore => _Group.expired,
            ExpiryStatus.expiringSoon => _Group.soon,
            ExpiryStatus.safe => _Group.safe,
            ExpiryStatus.unknown => _Group.noDate,
          }]!
          .add(p);
    }
    // Soonest date first inside each dated group.
    for (final g in [_Group.expired, _Group.soon, _Group.safe]) {
      groups[g]!.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
    }
    final shown = groups.values.fold(0, (n, l) => n + l.length);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (remindersOn == false) const _RemindersOffBanner(),
        _Filters(
          categories: categories,
          selected: _category,
          showConsumed: _showConsumed,
          onCategory: (c) => setState(() => _category = c),
          onShowConsumed: (v) => setState(() => _showConsumed = v),
        ),
        if (shown == 0)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Nothing here with these filters.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final MapEntry(key: group, value: items) in groups.entries)
          if (items.isNotEmpty) ...[
            _GroupHeader('${group.title} (${items.length})'),
            for (final p in items)
              _PurchaseTile(
                key: ValueKey(p.id),
                purchase: p,
                status: statusOf(p),
                today: today,
                display: settings.dateDisplay,
                onConsumed: () => _consume(p, consumed: p.consumedAt == null),
                onDelete: () => _delete(p),
                onTap: () => showPurchaseSheet(context, existing: p),
              ),
          ],
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text(
            "Status is based on the printed date only. Kindim can't tell if "
            'food has spoiled from bad storage.',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 56,
              color: AppColors.primary,
            ),
            SizedBox(height: 16),
            Text(
              'No purchases yet.\nScan a product and tap "I bought this".',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RemindersOffBanner extends ConsumerWidget {
  const _RemindersOffBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialBanner(
      leading: const Icon(Icons.notifications_off_outlined),
      content: const Text(
        'Reminders are off. Allow notifications to hear about food before '
        'it expires.',
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await safely(() => ref.read(remindersProvider).requestPermission());
            ref.invalidate(notificationsEnabledProvider);
          },
          child: const Text('Turn on'),
        ),
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.categories,
    required this.selected,
    required this.showConsumed,
    required this.onCategory,
    required this.onShowConsumed,
  });

  final Set<ProductCategory> categories;
  final ProductCategory? selected;
  final bool showConsumed;
  final ValueChanged<ProductCategory?> onCategory;
  final ValueChanged<bool> onShowConsumed;

  @override
  Widget build(BuildContext context) {
    final sorted = categories.toList()..sort((a, b) => a.index - b.index);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          FilterChip(
            label: const Text('Show consumed'),
            selected: showConsumed,
            onSelected: onShowConsumed,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onCategory(null),
          ),
          for (final c in sorted) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(c.label),
              selected: selected == c,
              onSelected: (on) => onCategory(on ? c : null),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
    ),
  );
}

class _PurchaseTile extends StatelessWidget {
  const _PurchaseTile({
    super.key,
    required this.purchase,
    required this.status,
    required this.today,
    required this.display,
    required this.onConsumed,
    required this.onDelete,
    required this.onTap,
  });

  final Purchase purchase;
  final ExpiryStatus status;
  final DateTime today;
  final DateDisplay display;
  final VoidCallback onConsumed;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = purchase;
    final consumed = p.consumedAt != null;
    final message = consumed
        ? 'Consumed'
        : expiryMessage(
            status: status,
            expiryDate: p.expiryDate,
            today: today,
            format: (d) => formatDate(d, display),
          );

    return Dismissible(
      key: ValueKey('dismiss-${p.id}'),
      background: _SwipeBackground(
        color: AppColors.safe,
        icon: consumed ? Icons.undo : Icons.check,
        label: consumed ? 'Not consumed' : 'Consumed',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: const _SwipeBackground(
        color: AppColors.danger,
        icon: Icons.delete_outline,
        label: 'Delete',
        alignment: Alignment.centerRight,
      ),
      onDismissed: (direction) =>
          direction == DismissDirection.startToEnd ? onConsumed() : onDelete(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Card(
          child: ListTile(
            onTap: onTap,
            title: Text(p.productName),
            subtitle: Text(
              '${p.quantity} × ${p.category.label}'
              '${p.priceNpr == null ? '' : ' · Rs ${p.priceNpr!.toStringAsFixed(0)}'}'
              '\n$message',
            ),
            isThreeLine: true,
            trailing: consumed ? null : ExpiryChip(status),
          ),
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
