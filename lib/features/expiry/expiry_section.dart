import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import '../settings/settings_provider.dart';
import 'date_picker_dialog.dart';
import 'expiry_capture.dart';

/// An expiry date being entered, with how it was found.
class ExpiryValue {
  const ExpiryValue({
    this.date,
    this.kind = ExpiryKind.expiry,
    this.source,
    this.mfgDate,
  });

  final DateTime? date;
  final ExpiryKind kind;
  final ExpirySource? source;
  final DateTime? mfgDate;
}

/// The expiry part of a form (plans.md §8.3): use-by or best-before, and
/// three ways to fill it in: scan the printed date, pick it (BS or AD), or
/// manufacture date + N months. Used by the add-purchase sheet and the
/// manual product form.
class ExpirySection extends ConsumerWidget {
  const ExpirySection({
    super.key,
    required this.value,
    required this.onChanged,
    this.title = 'Expiry',
    this.emptyHint = 'Optional, but needed for reminders',
  });

  final ExpiryValue value;
  final ValueChanged<ExpiryValue> onChanged;
  final String title;
  final String emptyHint;

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final choice = await scanExpiryDate(context, ref);
    if (choice == null) return;
    onChanged(
      ExpiryValue(
        date: choice.date,
        kind: choice.kind,
        source: choice.source,
        mfgDate: choice.mfgDate ?? value.mfgDate,
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final picked = await showBsAdDatePicker(
      context,
      display: ref.read(settingsProvider).dateDisplay,
      initial: value.date,
      title: value.kind == ExpiryKind.bestBefore
          ? 'Best before date'
          : 'Expiry date',
    );
    if (picked == null) return;
    onChanged(
      ExpiryValue(
        date: picked,
        kind: value.kind,
        source: ExpirySource.manual,
        mfgDate: value.mfgDate,
      ),
    );
  }

  Future<void> _fromMfg(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(DateTime, int)>(
      context: context,
      builder: (_) => _MfgPlusMonthsDialog(
        display: ref.read(settingsProvider).dateDisplay,
        initialMfg: value.mfgDate,
      ),
    );
    if (result == null) return;
    final (mfg, months) = result;
    onChanged(
      ExpiryValue(
        date: addMonths(mfg, months),
        kind: ExpiryKind.bestBefore,
        source: ExpirySource.computed,
        mfgDate: mfg,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = ref.watch(settingsProvider).dateDisplay;
    final text = Theme.of(context).textTheme;
    final expiry = value.date;
    final mfg = value.mfgDate;
    final details = [
      if (expiry != null) '= ${formatDateOther(expiry, display)}',
      if (mfg != null) 'Made: ${formatDate(mfg, display)}',
      if (value.source == ExpirySource.computed)
        'Calculated from the manufacture date',
    ].join('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: text.titleMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<ExpiryKind>(
          segments: const [
            ButtonSegment(
              value: ExpiryKind.expiry,
              label: Text('Use by / Expiry'),
            ),
            ButtonSegment(
              value: ExpiryKind.bestBefore,
              label: Text('Best before'),
            ),
          ],
          selected: {value.kind},
          onSelectionChanged: (s) => onChanged(
            ExpiryValue(
              date: value.date,
              kind: s.first,
              source: value.source,
              mfgDate: value.mfgDate,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(
              expiry == null ? 'No date yet' : formatDate(expiry, display),
            ),
            subtitle: Text(details.isEmpty ? emptyHint : details),
            trailing: expiry == null
                ? null
                : IconButton(
                    tooltip: 'Remove date',
                    icon: const Icon(Icons.clear),
                    onPressed: () => onChanged(ExpiryValue(kind: value.kind)),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _scan(context, ref),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Scan date'),
            ),
            OutlinedButton.icon(
              onPressed: () => _pick(context, ref),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Pick date'),
            ),
            OutlinedButton.icon(
              onPressed: () => _fromMfg(context, ref),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Mfg date + months'),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Best before N months from manufacture" (plans.md §8.3).
class _MfgPlusMonthsDialog extends StatefulWidget {
  const _MfgPlusMonthsDialog({required this.display, this.initialMfg});

  final DateDisplay display;
  final DateTime? initialMfg;

  @override
  State<_MfgPlusMonthsDialog> createState() => _MfgPlusMonthsDialogState();
}

class _MfgPlusMonthsDialogState extends State<_MfgPlusMonthsDialog> {
  late DateTime? _mfg = widget.initialMfg;
  final _months = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mfg = _mfg;
    final months = int.tryParse(_months.text);
    return AlertDialog(
      title: const Text('Manufacture date + months'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                mfg == null
                    ? 'Choose manufacture date'
                    : 'Made: ${formatDate(mfg, widget.display)}',
              ),
              onPressed: () async {
                final picked = await showBsAdDatePicker(
                  context,
                  display: widget.display,
                  initial: mfg,
                  title: 'Manufacture date',
                );
                if (picked != null) setState(() => _mfg = picked);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _months,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Best before (months)',
                suffixText: 'months',
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 60) {
                  return 'Enter 1 to 60 months';
                }
                return null;
              },
            ),
            if (mfg != null && months != null && months > 0 && months <= 60)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Best before: '
                  '${formatDate(addMonths(mfg, months), widget.display)}',
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate() || _mfg == null) return;
            Navigator.pop(context, (_mfg!, int.parse(_months.text)));
          },
          child: const Text('Use this'),
        ),
      ],
    );
  }
}
