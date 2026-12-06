import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_status_choice_chip.dart';

class CreateProjectStatusChips extends StatelessWidget {
  const CreateProjectStatusChips({
    super.key,
    required this.label,
    required this.options,
    required this.selectedValues,
    required this.onToggle,
  });

  final String label;
  final List<TaskProjectLookupOption> options;
  final Set<String> selectedValues;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectDetailsSectionLabel(label: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              CreateProjectStatusChoiceChip(
                label: option.text.isEmpty ? option.value : option.text,
                selected: selectedValues.contains(option.value),
                onTap: () => onToggle(option.value),
              ),
          ],
        ),
      ],
    );
  }
}
