import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../../core/dates/date_parser.dart';
import '../../core/db/enums.dart';
import '../settings/settings_provider.dart';
import 'date_picker_dialog.dart';
import 'expiry_ocr.dart';

/// The expiry chosen by the user.
class ExpiryChoice {
  const ExpiryChoice({
    required this.date,
    required this.kind,
    required this.source,
    this.mfgDate,
  });

  final DateTime date;
  final ExpiryKind kind;
  final ExpirySource source;
  final DateTime? mfgDate;
}

/// "Scan date": photo → text → date parser → the user confirms
/// (plans.md §8.3, §9). Falls back to the manual picker if no date is read.
Future<ExpiryChoice?> scanExpiryDate(
  BuildContext context,
  WidgetRef ref,
) async {
  final display = ref.read(settingsProvider).dateDisplay;
  final messenger = ScaffoldMessenger.of(context);

  String? text;
  try {
    text = await ref.read(expiryTextReaderProvider).captureAndRead();
  } catch (_) {
    text = '';
  }
  if (text == null || !context.mounted) return null; // camera cancelled

  final parsed = parseDates(text);
  if (parsed.candidates.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't read a date. Pick it instead.")),
    );
    final picked = await showBsAdDatePicker(
      context,
      display: display,
      title: 'Expiry date',
    );
    if (picked == null) return null;
    return ExpiryChoice(
      date: picked,
      kind: ExpiryKind.expiry,
      source: ExpirySource.manual,
    );
  }

  return showDialog<ExpiryChoice>(
    context: context,
    builder: (_) => ConfirmScannedDateDialog(parsed: parsed, display: display),
  );
}

/// Shows every date found, labelled MFD / EXP / BB, and lets the user pick
/// the expiry (plans.md §9: "OCR finds several dates").
class ConfirmScannedDateDialog extends StatefulWidget {
  const ConfirmScannedDateDialog({
    super.key,
    required this.parsed,
    required this.display,
  });

  final ParsedDates parsed;
  final DateDisplay display;

  @override
  State<ConfirmScannedDateDialog> createState() =>
      _ConfirmScannedDateDialogState();
}

typedef _Option = ({
  String tag,
  DateTime date,
  ExpiryKind kind,
  ExpirySource source,
  String? note,
});

class _ConfirmScannedDateDialogState extends State<ConfirmScannedDateDialog> {
  late final List<_Option> _options = _buildOptions();
  late int _selected = _initialSelection();

  List<_Option> _buildOptions() {
    final p = widget.parsed;
    final options = <_Option>[
      for (final c in p.candidates)
        (
          tag: switch (c.label) {
            DateLabel.expiry => 'EXP',
            DateLabel.bestBefore => 'BB',
            DateLabel.manufactured => 'MFD',
            DateLabel.unknown => 'Date',
          },
          date: c.date,
          kind: c.label == DateLabel.bestBefore
              ? ExpiryKind.bestBefore
              : ExpiryKind.expiry,
          source: ExpirySource.ocr,
          note: c.isBs ? 'Printed in BS: ${c.raw}' : 'Printed: ${c.raw}',
        ),
    ];
    final mfd = p.manufactured;
    final months = p.bestBeforeMonths;
    if (mfd != null && months != null) {
      options.add((
        tag: 'Calc',
        date: addMonths(mfd.date, months),
        kind: ExpiryKind.bestBefore,
        source: ExpirySource.computed,
        note: 'Manufacture date + $months months',
      ));
    }
    return options;
  }

  int _initialSelection() {
    final guess = widget.parsed.expiry;
    if (guess == null) return 0;
    final i = _options.indexWhere(
      (o) => o.date == guess.date && o.source == guess.source && o.tag != 'MFD',
    );
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Is this the expiry date?'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Choose the expiry or best-before date:'),
              const SizedBox(height: 8),
              for (final (i, o) in _options.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  selected: i == _selected,
                  leading: Icon(
                    i == _selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(
                    '${o.tag}  ${formatDate(o.date, widget.display)}',
                  ),
                  subtitle: Text(
                    '= ${formatDateOther(o.date, widget.display)}'
                    '${o.note == null ? '' : '\n${o.note}'}',
                  ),
                  onTap: () => setState(() => _selected = i),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final picked = await showBsAdDatePicker(
              context,
              display: widget.display,
              initial: _options[_selected].date,
              title: 'Expiry date',
            );
            if (picked != null && context.mounted) {
              Navigator.pop(
                context,
                ExpiryChoice(
                  date: picked,
                  kind: ExpiryKind.expiry,
                  source: ExpirySource.manual,
                  mfgDate: widget.parsed.manufactured?.date,
                ),
              );
            }
          },
          child: const Text('Pick another'),
        ),
        FilledButton(
          onPressed: () {
            final o = _options[_selected];
            Navigator.pop(
              context,
              ExpiryChoice(
                date: o.date,
                kind: o.kind,
                source: o.source,
                mfgDate: widget.parsed.manufactured?.date,
              ),
            );
          },
          child: const Text('Use this date'),
        ),
      ],
    );
  }
}
