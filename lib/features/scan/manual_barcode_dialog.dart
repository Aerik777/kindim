import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'barcode_utils.dart';

/// Asks the user to type a barcode. Returns the checked code, or null if cancelled.
Future<String?> showManualBarcodeDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _ManualBarcodeDialog(),
  );
}

class _ManualBarcodeDialog extends StatefulWidget {
  const _ManualBarcodeDialog();

  @override
  State<_ManualBarcodeDialog> createState() => _ManualBarcodeDialogState();
}

class _ManualBarcodeDialogState extends State<_ManualBarcodeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(extractGtin(_text.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter barcode'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _text,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 14,
          decoration: const InputDecoration(
            labelText: 'Barcode number',
            hintText: 'e.g. 8901058000290',
            helperText: 'The numbers under the barcode',
          ),
          validator: (value) {
            final code = value ?? '';
            if (code.isEmpty) return 'Enter the barcode number';
            if (![8, 12, 13, 14].contains(code.length)) {
              return 'Barcodes have 8, 12, 13 or 14 digits';
            }
            if (!isValidGtin(code)) {
              return "That number isn't a valid barcode. Check for typos.";
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Look up')),
      ],
    );
  }
}
