import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../../util/format.dart';
import '../widgets.dart';

Future<DateTime?> showTimeSheet(BuildContext context) {
  return showModalBottomSheet<DateTime>(context: context, builder: (_) => const _TimeSheet());
}

class _TimeSheet extends StatelessWidget {
  const _TimeSheet();

  @override
  Widget build(BuildContext context) {
    final colors = OiyaColors.of(context);
    final now = DateTime.now();
    var tonight = DateTime(now.year, now.month, now.day, 20);
    if (!tonight.isAfter(now)) {
      tonight = tonight.add(const Duration(days: 1));
    }
    final options = <({String label, DateTime at})>[
      (label: 'in an hour', at: now.add(const Duration(hours: 1))),
      (label: 'tonight', at: tonight),
      (label: 'tomorrow morning', at: DateTime(now.year, now.month, now.day + 1, 9)),
    ];

    return SheetBody(
      bottom: OiyaSpace.xl,
      children: [
        Text('when?', style: OiyaType.display(colors)),
        const SizedBox(height: OiyaSpace.xs),
        Text('pick a moment.', style: OiyaType.body(colors)),
        const SizedBox(height: OiyaSpace.lg),
        for (final option in options) ...[
          SheetRow(title: option.label, subtitle: timeLabel(option.at), onTap: () => Navigator.pop(context, option.at)),
        ],
        SheetRow(title: 'pick a time', subtitle: 'date and clock', onTap: () => _pick(context)),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !context.mounted) return;
    var at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    Navigator.pop(context, at);
  }
}
