import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_multi_select_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_select_field.dart';

class CreateProjectMultiOptionDropdown extends StatelessWidget {
  const CreateProjectMultiOptionDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggle,
    required this.noneLabel,
  });

  final String label;
  final List<TaskProjectLookupOption> options;
  final Set<String> selectedValues;
  final ValueChanged<String> onToggle;
  final String noneLabel;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    final selectedLabels = [
      for (final option in options)
        if (selectedValues.contains(option.value))
          option.text.isEmpty ? option.value : option.text,
    ];
    final display = selectedLabels.isEmpty
        ? noneLabel
        : selectedLabels.join(', ');

    return CreateProjectMultiSelectField(
      label: label,
      selectedValues: selectedValues,
      displayText: display,
      options: [
        for (final option in options)
          CreateProjectSelectOption(
            value: option.value,
            label: option.text.isEmpty ? option.value : option.text,
          ),
      ],
      onToggle: onToggle,
    );
  }
}
