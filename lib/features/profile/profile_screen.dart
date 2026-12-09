import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/nutrition/nutrition_rules.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import 'limits_calculator.dart';
import 'profile_form.dart';
import 'profile_repository.dart';

/// The Profile tab (plans.md §6.3): health profile, limits, settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final limits = ref.watch(dailyLimitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/profile/settings'),
          ),
        ],
      ),
      body: switch (profile) {
        AsyncData(value: null) => ProfileForm(onSaved: () {}),
        AsyncData(value: final HealthProfileData p) => _Summary(
          profile: p,
          limits: limits!,
        ),
        AsyncError() => const Center(
          child: Text("Couldn't load your profile."),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ProfileForm(existing: profile, onSaved: () => context.pop()),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.profile, required this.limits});

  final HealthProfileData profile;
  final DailyLimits limits;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final age = DateTime.now().year - p.birthYear;
    final text = Theme.of(context).textTheme;
    final heading = text.titleMedium?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.bold,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your profile', style: heading),
                const SizedBox(height: 8),
                Text(
                  '$age years · ${p.sex.label} · '
                  '${_n(p.heightCm)} cm · ${_n(p.weightKg)} kg',
                ),
                Text(p.activityLevel.label),
                Text(
                  p.householdSize == 1
                      ? 'Food bought for 1 person'
                      : 'Food shared by ${p.householdSize} people',
                ),
                if (p.conditions.isNotEmpty)
                  Text(p.conditions.map((c) => c.label).join(', ')),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/profile/edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit profile'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Your daily limits (per person)', style: heading),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final n in Nutrient.values)
                ListTile(
                  dense: true,
                  title: Text(n.label),
                  trailing: Text(
                    '${n.isTarget
                        ? 'at least '
                        : n == Nutrient.energy
                        ? 'about '
                        : 'up to '}'
                    '${n == Nutrient.energy ? formatKcal(limits[n]) : formatGrams(limits[n])}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Based on WHO guidelines, with ICMR-NIN (India) values for protein '
          'and AHA values for some conditions. Sugar uses total sugars, a '
          'cautious approximation of the WHO free-sugar limit.\n\n'
          'General information, not medical advice. Consult a health '
          'professional.',
          style: text.bodySmall,
        ),
      ],
    );
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
}
