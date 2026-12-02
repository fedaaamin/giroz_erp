import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_picker_field.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/task_date_time_fields.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/task_priority_chips.dart';

/// Salesman, title, due date/time and priority of a new task.
class AssignTaskDetailsFields extends StatelessWidget {
  const AssignTaskDetailsFields({
    super.key,
    required this.repLabel,
    required this.onPickRep,
    required this.titleController,
    required this.date,
    required this.time,
    required this.onDatePicked,
    required this.onTimePicked,
    required this.priority,
    required this.onPriorityChanged,
    this.showRepPicker = true,
    this.showTitle = true,
    this.showPriority = true,
  });

  final String? repLabel;
  final VoidCallback onPickRep;
  final TextEditingController titleController;
  final DateTime? date;
  final TimeOfDay? time;
  final ValueChanged<DateTime> onDatePicked;
  final ValueChanged<TimeOfDay> onTimePicked;
  final TaskPriority priority;
  final ValueChanged<TaskPriority> onPriorityChanged;
  final bool showRepPicker;
  final bool showTitle;
  final bool showPriority;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showRepPicker) ...[
          ManagerPickerField(
            label: l10n.salesmanRequired,
            hint: l10n.pickSalesman,
            valueText: repLabel,
            onTap: onPickRep,
          ),
          const SizedBox(height: 16),
        ],
        if (showTitle) ...[
          TextField(
            controller: titleController,
            decoration: InputDecoration(labelText: l10n.taskTitle),
            textInputAction: TextInputAction.done,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          l10n.taskDateTime,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TaskDateTimeFields(
          date: date,
          time: time,
          onDatePicked: onDatePicked,
          onTimePicked: onTimePicked,
        ),
        if (showPriority) ...[
          const SizedBox(height: 16),
          Text(
            l10n.taskPriority,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TaskPriorityChips(selected: priority, onSelected: onPriorityChanged),
        ],
      ],
    );
  }
}
