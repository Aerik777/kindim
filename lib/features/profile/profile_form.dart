import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import 'profile_repository.dart';

extension SexLabel on Sex {
  String get label => switch (this) {
    Sex.male => 'Male',
    Sex.female => 'Female',
    Sex.other => 'Other',
  };
}

extension ActivityLabel on ActivityLevel {
  String get label => switch (this) {
    ActivityLevel.sedentary => 'Sedentary (little exercise)',
    ActivityLevel.light => 'Light (1–3 days a week)',
    ActivityLevel.moderate => 'Moderate (3–5 days a week)',
    ActivityLevel.active => 'Active (6–7 days a week)',
  };
}

extension ConditionLabel on HealthCondition {
  String get label => switch (this) {
    HealthCondition.diabetes => 'Diabetes',
    HealthCondition.hypertension => 'High blood pressure',
    HealthCondition.highCholesterol => 'High cholesterol',
    HealthCondition.heartDisease => 'Heart disease',
  };
}

/// Health profile form (plans.md F9). Calls [onSaved] after saving.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, this.existing, required this.onSaved});

  final HealthProfileData? existing;
  final VoidCallback onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _birthYear = TextEditingController(
    text: widget.existing?.birthYear.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: _num(widget.existing?.heightCm),
  );
  late final _weight = TextEditingController(
    text: _num(widget.existing?.weightKg),
  );
  late Sex? _sex = widget.existing?.sex;
  late ActivityLevel? _activity = widget.existing?.activityLevel;
  late int _household = widget.existing?.householdSize ?? 1;
  late final Set<HealthCondition> _conditions = {
    ...?widget.existing?.conditions,
  };
  bool _saving = false;

  static String _num(double? v) => v == null
      ? ''
      : v == v.roundToDouble()
      ? v.round().toString()
      : v.toString();

  @override
  void dispose() {
    _birthYear.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  static double? _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  String? Function(String?) _range(double min, double max, String unit) => (v) {
    final n = _parse(v ?? '');
    if (n == null) return 'Required';
    if (n < min || n > max) {
      return 'Enter ${min.round()}–${max.round()} $unit';
    }
    return null;
  };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .save(
            HealthProfileCompanion(
              birthYear: Value(int.parse(_birthYear.text.trim())),
              sex: Value(_sex!),
              heightCm: Value(_parse(_height.text)!),
              weightKg: Value(_parse(_weight.text)!),
              activityLevel: Value(_activity!),
              householdSize: Value(_household),
              conditions: Value(
                HealthCondition.values.where(_conditions.contains).toList(),
              ),
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile saved')));
      widget.onSaved();
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save your profile. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().year;
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold);

    return Form(
      key: _formKey,
      // Not a lazy ListView: fields scrolled out of view would be
      // dropped and skip validation.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Used to work out your daily limits. It stays on this phone '
              'unless you turn on cloud sync.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _birthYear,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Birth year (AD) *',
                helperText: 'The limits are designed for adults',
              ),
              validator: (v) {
                final y = int.tryParse(v ?? '');
                if (y == null) return 'Required';
                if (y < thisYear - 110 || y > thisYear - 10) {
                  return 'Enter a year from ${thisYear - 110} to ${thisYear - 10}';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('Sex *', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            FormField<Sex>(
              initialValue: _sex,
              validator: (_) => _sex == null ? 'Choose one' : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<Sex>(
                    emptySelectionAllowed: true,
                    segments: [
                      for (final s in Sex.values)
                        ButtonSegment(value: s, label: Text(s.label)),
                    ],
                    selected: {?_sex},
                    onSelectionChanged: (s) {
                      setState(() => _sex = s.firstOrNull);
                      field.didChange(_sex);
                    },
                  ),
                  if (field.errorText case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _height,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Height *',
                      suffixText: 'cm',
                    ),
                    validator: _range(80, 250, 'cm'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weight,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Weight *',
                      suffixText: 'kg',
                    ),
                    validator: _range(20, 300, 'kg'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ActivityLevel>(
              initialValue: _activity,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Activity level *'),
              items: [
                for (final a in ActivityLevel.values)
                  DropdownMenuItem(value: a, child: Text(a.label)),
              ],
              onChanged: (a) => setState(() => _activity = a),
              validator: (a) => a == null ? 'Choose one' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('People sharing the food you buy')),
                IconButton.outlined(
                  tooltip: 'One less person',
                  onPressed: _household > 1
                      ? () => setState(() => _household--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 36,
                  child: Text('$_household', textAlign: TextAlign.center),
                ),
                IconButton.outlined(
                  tooltip: 'One more person',
                  onPressed: _household < 20
                      ? () => setState(() => _household++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Health conditions', style: heading),
            const Text('Stricter limits apply for these.'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in HealthCondition.values)
                  FilterChip(
                    label: Text(c.label),
                    selected: _conditions.contains(c),
                    onSelected: (on) => setState(
                      () => on ? _conditions.add(c) : _conditions.remove(c),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(_saving ? 'Saving…' : 'Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}
