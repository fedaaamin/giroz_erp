import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_field_label.dart';

class CreateTaskDropdownField extends StatelessWidget {
  const CreateTaskDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  factory CreateTaskDropdownField.fromLookup({
    Key? key,
    required String label,
    required String value,
    required List<TaskProjectLookupOption> options,
    required ValueChanged<String> onChanged,
    FormFieldValidator<String>? validator,
  }) {
    return CreateTaskDropdownField(
      key: key,
      label: label,
      value: value,
      onChanged: onChanged,
      validator: validator,
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option.value,
            child: Text(
              option.text.isEmpty ? option.value : option.text,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CreateTaskFieldLabel(label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value.isEmpty ? null : value,
          decoration: createTaskFieldDeco(context),
          borderRadius: BorderRadius.circular(14),
          items: items,
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
          validator: validator,
        ),
      ],
    );
  }
}
