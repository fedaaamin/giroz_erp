import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';

class AllTasksFilterLookupField extends StatelessWidget {
  const AllTasksFilterLookupField({
    super.key,
    required this.label,
    required this.hint,
    required this.clearLabel,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    required this.decoration,
    this.maxMenuHeight,
  });

  final String label;
  final String hint;
  final String clearLabel;
  final List<TaskProjectLookupOption> options;
  final String? selectedValue;
  final ValueChanged<String?> onChanged;
  final InputDecoration decoration;
  final double? maxMenuHeight;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrFilterFieldLabel(label),
        HrAttendanceFilterDropdownField<String>(
          decoration: decoration,
          value: selectedValue,
          hint: Text(hint),
          clearLabel: clearLabel,
          maxMenuHeight: maxMenuHeight,
          items: [
            for (final option in options)
              DropdownMenuItem<String>(
                value: option.value,
                child: Text(
                  option.text.isEmpty ? option.value : option.text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurface,
                  ),
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
