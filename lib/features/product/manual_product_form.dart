import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/enums.dart';
import '../../core/theme/app_colors.dart';
import '../expiry/expiry_section.dart';
import '../expiry/reminders.dart';
import '../purchases/purchase_repository.dart';
import 'category_labels.dart';
import 'product_repository.dart';

/// Form for a product that wasn't found (plans.md F3).
/// Saved with source = custom, so Open Food Facts never overwrites it.
class ManualProductForm extends ConsumerStatefulWidget {
  const ManualProductForm({
    super.key,
    required this.barcode,
    required this.onSaved,
    this.intro,
  });

  final String barcode;
  final VoidCallback onSaved;

  /// Optional message shown above the form.
  final String? intro;

  @override
  ConsumerState<ManualProductForm> createState() => _ManualProductFormState();
}

class _ManualProductFormState extends ConsumerState<ManualProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _pack = TextEditingController();
  final _energy = TextEditingController();
  final _fat = TextEditingController();
  final _satFat = TextEditingController();
  final _carbs = TextEditingController();
  final _sugars = TextEditingController();
  final _fiber = TextEditingController();
  final _protein = TextEditingController();
  final _salt = TextEditingController();
  ProductCategory? _category;
  ExpiryValue _expiry = const ExpiryValue();
  bool _saving = false;

  List<TextEditingController> get _all => [
    _name, _brand, _pack, _energy, _fat, _satFat, //
    _carbs, _sugars, _fiber, _protein, _salt,
  ];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  /// Accepts "3.5" and "3,5". Empty = unknown.
  static double? _number(TextEditingController c) {
    final text = c.text.trim().replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final brand = _brand.text.trim();
    final expiry = _expiry;
    try {
      final product = await ref
          .read(productRepositoryProvider)
          .saveCustom(
            widget.barcode,
            ProductsCompanion(
              name: Value(_name.text.trim()),
              brand: Value(brand.isEmpty ? null : brand),
              category: Value(_category!),
              packSizeG: Value(_number(_pack)),
              energyKcal100g: Value(_number(_energy)),
              fat100g: Value(_number(_fat)),
              satFat100g: Value(_number(_satFat)),
              carbs100g: Value(_number(_carbs)),
              sugars100g: Value(_number(_sugars)),
              fiber100g: Value(_number(_fiber)),
              protein100g: Value(_number(_protein)),
              salt100g: Value(_number(_salt)),
            ),
          );
      // With an expiry date, the item is also added to Purchases, which
      // schedules its reminders (plans.md §8.4).
      if (expiry.date != null) {
        await askForRemindersOnce(ref);
        await ref
            .read(purchaseRepositoryProvider)
            .addFromProduct(
              product,
              PurchaseInput(
                expiryDate: expiry.date,
                expiryKind: expiry.kind,
                expirySource: expiry.source,
                mfgDate: expiry.mfgDate,
              ),
            );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            expiry.date == null
                ? 'Product saved'
                : "Product saved and added to Purchases. You'll get a "
                      'reminder before it expires.',
          ),
        ),
      );
      widget.onSaved();
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save the product. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      // Not a lazy ListView: fields scrolled out of view would be
      // dropped and skip validation.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.intro case final intro?) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightTeal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(intro),
              ),
              const SizedBox(height: 16),
            ],
            Text('Barcode: ${widget.barcode}', style: text.bodyMedium),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Product name *'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter the product name'
                  : null,
            ),
            TextFormField(
              controller: _brand,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Brand'),
            ),
            DropdownButtonFormField<ProductCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category *'),
              items: [
                for (final c in ProductCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (c) => setState(() => _category = c),
              validator: (c) => c == null ? 'Choose a category' : null,
            ),
            const SizedBox(height: 16),
            _NumberField(
              controller: _pack,
              label: 'Pack size',
              suffix: 'g or ml',
              max: 100000,
              allowZero: false,
            ),
            const SizedBox(height: 24),
            Text(
              'Nutrition per 100 g',
              style: text.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Copy from the label. Leave blank if it isn\'t printed.',
            ),
            const SizedBox(height: 8),
            _NumberField(
              controller: _energy,
              label: 'Energy',
              suffix: 'kcal',
              max: 900,
            ),
            _NumberField(controller: _fat, label: 'Fat', suffix: 'g'),
            _NumberField(
              controller: _satFat,
              label: 'of which saturates',
              suffix: 'g',
              notMoreThan: (_fat, 'fat'),
            ),
            _NumberField(
              controller: _carbs,
              label: 'Carbohydrate',
              suffix: 'g',
            ),
            _NumberField(
              controller: _sugars,
              label: 'of which sugars',
              suffix: 'g',
              notMoreThan: (_carbs, 'carbohydrate'),
            ),
            _NumberField(controller: _fiber, label: 'Fibre', suffix: 'g'),
            _NumberField(controller: _protein, label: 'Protein', suffix: 'g'),
            _NumberField(controller: _salt, label: 'Salt', suffix: 'g'),
            const SizedBox(height: 24),
            ExpirySection(
              title: 'Expiry date',
              emptyHint:
                  'Add the date printed on the packet to get a reminder '
                  'before it expires',
              value: _expiry,
              onChanged: (v) => setState(() => _expiry = v),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(_saving ? 'Saving…' : 'Save product'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    this.max = 100,
    this.allowZero = true,
    this.notMoreThan,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final double max;
  final bool allowZero;

  /// Another field this one can't exceed, e.g. saturates <= fat.
  final (TextEditingController, String)? notMoreThan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        validator: (_) {
          final value = _ManualProductFormState._number(controller);
          if (controller.text.trim().isEmpty) return null;
          if (value == null) return 'Enter a number';
          if (value < 0 || (!allowZero && value == 0)) {
            return 'Must be more than 0';
          }
          if (value > max) return 'Must be ${max.round()} or less';
          if (notMoreThan case (final other, final name)) {
            final limit = _ManualProductFormState._number(other);
            if (limit != null && value > limit) {
              return "Can't be more than $name";
            }
          }
          return null;
        },
      ),
    );
  }
}
