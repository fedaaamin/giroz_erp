import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_select_field.dart';

class CreateProjectOptionDropdown extends StatelessWidget {
  const CreateProjectOptionDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.noneLabel,
  });

  final String label;
  final List<TaskProjectLookupOption> options;
  final String value;
  final ValueChanged<String> onChanged;
  final String noneLabel;

  @override
  Widget build(BuildContext context) {
    final display = value.isEmpty
        ? noneLabel
        : options
            .where((option) => option.value == value)
            .map((option) => option.text.isEmpty ? option.value : option.text)
            .firstOrNull ??
            value;

    return CreateProjectSelectField(
      label: label,
      value: value,
      displayText: display,
      options: [
        CreateProjectSelectOption(value: '', label: noneLabel),
        for (final option in options)
          CreateProjectSelectOption(
            value: option.value,
            label: option.text.isEmpty ? option.value : option.text,
          ),
      ],
      onChanged: onChanged,
    );
  }
}
