import 'package:material_ui/material_ui.dart';

import '../../core/dates/bs_ad.dart';
import '../settings/settings_provider.dart';

/// Earliest and latest dates the pickers offer: about BS 2071–2099.
final pickerFirstDate = DateTime.utc(2015);
final pickerLastDate = DateTime.utc(2042, 12, 31);

/// A date picker with a BS/AD toggle (plans.md §8.3). Returns the AD
/// calendar day as midnight UTC, or null if cancelled.
Future<DateTime?> showBsAdDatePicker(
  BuildContext context, {
  required DateDisplay display,
  DateTime? initial,
  String title = 'Choose a date',
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _BsAdDatePickerDialog(
      title: title,
      display: display,
      initial: asDate(initial ?? DateTime.now()),
    ),
  );
}

class _BsAdDatePickerDialog extends StatefulWidget {
  const _BsAdDatePickerDialog({
    required this.title,
    required this.display,
    required this.initial,
  });

  final String title;
  final DateDisplay display;
  final DateTime initial;

  @override
  State<_BsAdDatePickerDialog> createState() => _BsAdDatePickerDialogState();
}

class _BsAdDatePickerDialogState extends State<_BsAdDatePickerDialog> {
  late DateDisplay _mode = widget.display;
  late DateTime _date = _clamp(widget.initial);

  static DateTime _clamp(DateTime d) => d.isBefore(pickerFirstDate)
      ? pickerFirstDate
      : d.isAfter(pickerLastDate)
      ? pickerLastDate
      : d;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<DateDisplay>(
                segments: const [
                  ButtonSegment(value: DateDisplay.bs, label: Text('BS')),
                  ButtonSegment(value: DateDisplay.ad, label: Text('AD')),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 12),
              if (_mode == DateDisplay.ad)
                CalendarDatePicker(
                  // CalendarDatePicker works in local time.
                  initialDate: DateTime(_date.year, _date.month, _date.day),
                  firstDate: DateTime(pickerFirstDate.year),
                  lastDate: DateTime(
                    pickerLastDate.year,
                    pickerLastDate.month,
                    pickerLastDate.day,
                  ),
                  onDateChanged: (d) => setState(
                    () => _date = DateTime.utc(d.year, d.month, d.day),
                  ),
                )
              else
                _BsFields(
                  date: _date,
                  onChanged: (d) => setState(() => _date = _clamp(d)),
                ),
              const SizedBox(height: 8),
              Text(
                '${formatDate(_date, _mode)}\n'
                '= ${formatDateOther(_date, _mode)}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _date),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// Year, month and day dropdowns in Bikram Sambat. Days follow BS rules, so
/// a month can have 29 to 32 days.
class _BsFields extends StatelessWidget {
  const _BsFields({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final bs = adToBs(date);
    final firstYear = adToBs(pickerFirstDate).year;
    final lastYear = adToBs(pickerLastDate).year;
    final days = bsDaysInMonth(bs.year, bs.month);

    void change({int? year, int? month, int? day}) {
      final y = year ?? bs.year;
      final m = month ?? bs.month;
      final maxDay = bsDaysInMonth(y, m);
      final d = (day ?? bs.day).clamp(1, maxDay);
      onChanged(bsToAd(y, m, d)!);
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int>(
            initialValue: bs.year,
            key: ValueKey('y${bs.year}'),
            decoration: const InputDecoration(labelText: 'Year'),
            items: [
              for (var y = firstYear; y <= lastYear; y++)
                DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (y) => change(year: y),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: DropdownButtonFormField<int>(
            initialValue: bs.month,
            key: ValueKey('m${bs.month}'),
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Month'),
            items: [
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem(value: m, child: Text(bsMonthNames[m - 1])),
            ],
            onChanged: (m) => change(month: m),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<int>(
            initialValue: bs.day,
            key: ValueKey('d${bs.day}-$days'),
            decoration: const InputDecoration(labelText: 'Day'),
            items: [
              for (var d = 1; d <= days; d++)
                DropdownMenuItem(value: d, child: Text('$d')),
            ],
            onChanged: (d) => change(day: d),
          ),
        ),
      ],
    );
  }
}
