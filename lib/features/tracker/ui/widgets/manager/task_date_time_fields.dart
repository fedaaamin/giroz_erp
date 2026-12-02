import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_field.dart';

/// Date and time pickers side by side (both required to save a task).
class TaskDateTimeFields extends StatelessWidget {
  const TaskDateTimeFields({
    super.key,
    required this.date,
    required this.time,
    required this.onDatePicked,
    required this.onTimePicked,
  });

  final DateTime? date;
  final TimeOfDay? time;
  final ValueChanged<DateTime> onDatePicked;
  final ValueChanged<TimeOfDay> onTimePicked;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: ManagerPickerField(
            label: '${l10n.taskDate} *',
            hint: l10n.pickTaskDate,
            valueText: date == null ? null : AppFormat.date(date!),
            trailingIcon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ManagerPickerField(
            label: '${l10n.taskTime} *',
            hint: l10n.pickTaskTime,
            valueText: time == null ? null : _formatTime(time!),
            trailingIcon: Icons.access_time,
            onTap: () => _pickTime(context),
          ),
        ),
      ],
    );
  }

  String _formatTime(TimeOfDay value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    onDatePicked(DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: time ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    onTimePicked(picked);
  }
}
