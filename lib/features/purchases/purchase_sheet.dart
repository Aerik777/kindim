import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import '../expiry/expiry_section.dart';
import '../expiry/reminders.dart';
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
    final text = Theme.of(context).textTheme;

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
              ExpirySection(
                value: ExpiryValue(
                  date: _input.expiryDate,
                  kind: _input.expiryKind,
                  source: _input.expirySource,
                  mfgDate: _input.mfgDate,
                ),
                onChanged: (v) => _set(
                  expiryDate: () => v.date,
                  kind: v.kind,
                  source: () => v.source,
                  mfgDate: () => v.mfgDate,
                ),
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
