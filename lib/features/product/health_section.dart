import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/nutrition/nutrition_rules.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../insights/insights_repository.dart';
import '../insights/period.dart';
import '../profile/profile_repository.dart';
import '../purchases/purchase_repository.dart';
import 'health_warning.dart';

/// What was bought this week (Sunday to Saturday), for the weekly check.
/// Refreshes whenever purchases change.
final weekTotalsProvider = FutureProvider.autoDispose<Map<Nutrient, double>>((
  ref,
) async {
  ref.watch(purchasesProvider);
  final week = thisWeek(DateTime.now());
  final totals = await ref
      .watch(insightsRepositoryProvider)
      .nutritionBetween(week.start, week.end);
  return totals.totals;
});

/// The health part of product details: warning banner and share of the
/// daily limit per person (plans.md §8.5), or a prompt to set up a profile.
class ProductHealthSection extends ConsumerWidget {
  const ProductHealthSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final limits = ref.watch(dailyLimitsProvider);
    if (profileState.isLoading) return const SizedBox.shrink();

    final profile = profileState.value;
    if (profile == null || limits == null) return const _ProfilePrompt();

    final warning = evaluateWarning(
      product: product,
      limits: limits,
      householdSize: profile.householdSize,
      conditions: profile.conditions,
      weekTotals: ref.watch(weekTotalsProvider).value,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warning.showBanner) ...[
          WarningBanner(messages: [...warning.reasons, ...warning.weekly]),
          const SizedBox(height: 16),
        ],
        Text(
          profile.householdSize == 1
              ? 'One pack vs your daily limits'
              : 'One pack shared by ${profile.householdSize} people',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (warning.shares.isEmpty)
          const Text(
            "The pack size or nutrition isn't known, so the share of your "
            "daily limit can't be worked out.",
          )
        else
          for (final s in warning.shares) _ShareBar(share: s),
      ],
    );
  }
}

/// The warning banner (plans.md §8.5 step 2), with the disclaimer.
class WarningBanner extends StatelessWidget {
  const WarningBanner({super.key, required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Health warning',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.08),
          border: Border.all(color: AppColors.danger),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.danger),
                SizedBox(width: 8),
                Text(
                  'Think before you buy',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final m in messages)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('• $m'),
              ),
            const SizedBox(height: 8),
            const Text(
              'General information, not medical advice.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.share});

  final PackShare share;

  @override
  Widget build(BuildContext context) {
    final s = share;
    final color = s.share >= packWarningShare
        ? AppColors.danger
        : s.share >= 0.25
        ? AppColors.warning
        : AppColors.safe;
    final text =
        '${s.nutrient.label}: ${formatGrams(s.perPerson)} = '
        '${s.percent}% of the daily limit (${formatGrams(s.limit)})';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: s.share.clamp(0, 1).toDouble(),
                minHeight: 8,
                color: color,
                backgroundColor: AppColors.lightTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when there is no profile (plans.md §8.5 step 4, Day 11 prompt).
class _ProfilePrompt extends StatelessWidget {
  const _ProfilePrompt();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.lightTeal,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'See how this fits your daily limits',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Set up your health profile to get personal warnings when you '
              'scan.',
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => context.go('/profile'),
              child: const Text('Set up profile'),
            ),
          ],
        ),
      ),
    );
  }
}
