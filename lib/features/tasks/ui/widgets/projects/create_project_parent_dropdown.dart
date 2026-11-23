import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_select_field.dart';

class CreateProjectParentDropdown extends StatelessWidget {
  const CreateProjectParentDropdown({
    super.key,
    required this.label,
    required this.noneLabel,
    required this.projects,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String noneLabel;
  final List<TaskProject> projects;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final valueKey = value == null ? '' : '$value';
    final display = value == null
        ? noneLabel
        : projects
            .where((project) => project.id == value)
            .map((project) => project.title)
            .firstOrNull ??
            noneLabel;

    return CreateProjectSelectField(
      label: label,
      value: valueKey,
      displayText: display,
      options: [
        CreateProjectSelectOption(value: '', label: noneLabel),
        for (final project in projects)
          CreateProjectSelectOption(
            value: '${project.id}',
            label: project.title,
          ),
      ],
      onChanged: (next) {
        if (next.isEmpty) {
          onChanged(null);
          return;
        }
        onChanged(int.tryParse(next));
      },
    );
  }
}
