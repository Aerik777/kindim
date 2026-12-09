import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import '../expiry/date_picker_dialog.dart';
import '../expiry/expiry_capture.dart';
import '../expiry/reminders.dart';
import '../settings/settings_provider.dart';
import 'purchase_repository.dart';

/// The add-purchase bottom sheet (plans.md §8.2), also used to edit one.
/// Pass [product] to add a new purchase, or [existing] to edit.
/// Returns true if something was saved.
Future<bool?> showPurchaseSheet(
  BuildContext context, {
  Product? product,
  Purchase? existing,
}) {
  assert((product == null) != (existing == null));
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => PurchaseSheet(product: product, existing: existing),
  );
}

class PurchaseSheet extends ConsumerStatefulWidget {
  const PurchaseSheet({super.key, this.product, this.existing});

  final Product? product;
  final Purchase? existing;

  @override
  ConsumerState<PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends ConsumerState<PurchaseSheet> {
  final _formKey = GlobalKey<FormState>();
  late PurchaseInput _input = widget.existing == null
      ? const PurchaseInput()
      : PurchaseInput.from(widget.existing!);
  late final _price = TextEditingController(
    text: _input.priceNpr == null ? '' : _formatPrice(_input.priceNpr!),
  );
  bool _saving = false;

  static String _formatPrice(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  String get _name =>
      widget.product?.name ?? widget.existing?.productName ?? '';

  void _set({
    int? quantity,
    DateTime? Function()? mfgDate,
    DateTime? Function()? expiryDate,
    ExpiryKind? kind,
    ExpirySource? Function()? source,
  }) {
    setState(() {
      _input = PurchaseInput(
        quantity: quantity ?? _input.quantity,
        priceNpr: _input.priceNpr,
        mfgDate: mfgDate != null ? mfgDate() : _input.mfgDate,
        expiryDate: expiryDate != null ? expiryDate() : _input.expiryDate,
        expiryKind: kind ?? _input.expiryKind,
        expirySource: source != null ? source() : _input.expirySource,
      );
    });
  }

  Future<void> _scanDate() async {
    final choice = await scanExpiryDate(context, ref);
    if (choice == null) return;
    _set(
      expiryDate: () => choice.date,
      kind: choice.kind,
      source: () => choice.source,
      mfgDate: () => choice.mfgDate ?? _input.mfgDate,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showBsAdDatePicker(
      context,
      display: ref.read(settingsProvider).dateDisplay,
      initial: _input.expiryDate,
      title: _input.expiryKind == ExpiryKind.bestBefore
          ? 'Best before date'
          : 'Expiry date',
    );
    if (picked == null) return;
    _set(expiryDate: () => picked, source: () => ExpirySource.manual);
  }

  Future<void> _fromMfg() async {
    final result = await showDialog<(DateTime, int)>(
      context: context,
      builder: (_) => _MfgPlusMonthsDialog(
        display: ref.read(settingsProvider).dateDisplay,
        initialMfg: _input.mfgDate,
      ),
    );
    if (result == null) return;
    final (mfg, months) = result;
    _set(
      mfgDate: () => mfg,
      expiryDate: () => addMonths(mfg, months),
      kind: ExpiryKind.bestBefore,
      source: () => ExpirySource.computed,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final priceText = _price.text.trim().replaceAll(',', '');
    final input = PurchaseInput(
      quantity: _input.quantity,
      priceNpr: priceText.isEmpty ? null : double.parse(priceText),
      mfgDate: _input.mfgDate,
      expiryDate: _input.expiryDate,
      expiryKind: _input.expiryKind,
      expirySource: _input.expirySource,
    );
    setState(() => _saving = true);
    final repo = ref.read(purchaseRepositoryProvider);
    try {
      if (input.expiryDate != null) await askForRemindersOnce(ref);
      if (widget.existing case final existing?) {
        await repo.updateDetails(existing.id, input);
      } else {
        await repo.addFromProduct(widget.product!, input);
      }
      if (mounted) Navigator.pop(context, true);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = ref.watch(settingsProvider).dateDisplay;
    final text = Theme.of(context).textTheme;
    final expiry = _input.expiryDate;
    final mfg = _input.mfgDate;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        // Not a lazy ListView: the sheet is short, and every field must
        // exist for validation and scrolling to it.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existing == null ? 'I bought this' : 'Edit purchase',
                style: text.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(_name, style: text.bodyLarge),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Text('Quantity (packs)')),
                  IconButton.outlined(
                    tooltip: 'One less',
                    onPressed: _input.quantity > 1
                        ? () => _set(quantity: _input.quantity - 1)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${_input.quantity}',
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'One more',
                    onPressed: _input.quantity < 99
                        ? () => _set(quantity: _input.quantity + 1)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Total price (optional)',
                  prefixText: 'Rs ',
                ),
                validator: (v) {
                  final t = (v ?? '').trim().replaceAll(',', '');
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  if (n == null) return 'Enter a number';
                  if (n <= 0) return 'Must be more than 0';
                  if (n > 1000000) return 'Must be 10,00,000 or less';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Expiry',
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
                selected: {_input.expiryKind},
                onSelectionChanged: (s) => _set(kind: s.first),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(
                    expiry == null
                        ? 'No date yet'
                        : formatDate(expiry, display),
                  ),
                  subtitle: Text(
                    [
                      if (expiry != null)
                        '= ${formatDateOther(expiry, display)}',
                      if (mfg != null) 'Made: ${formatDate(mfg, display)}',
                      if (_input.expirySource == ExpirySource.computed)
                        'Calculated from the manufacture date',
                    ].join('\n').ifEmpty('Optional, but needed for reminders'),
                  ),
                  trailing: expiry == null
                      ? null
                      : IconButton(
                          tooltip: 'Remove date',
                          icon: const Icon(Icons.clear),
                          onPressed: () => _set(
                            expiryDate: () => null,
                            mfgDate: () => null,
                            source: () => null,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _scanDate,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Scan date'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: const Text('Pick date'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _fromMfg,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Mfg date + months'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(
                  _saving
                      ? 'Saving…'
                      : widget.existing == null
                      ? 'Add to purchases'
                      : 'Save changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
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
