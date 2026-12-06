import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_field_deco.dart';

class CreateProjectTextField extends StatelessWidget {
  const CreateProjectTextField({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.validator,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectDetailsSectionLabel(label: label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          textInputAction: textInputAction,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: createProjectFieldDeco(scheme, isDark),
        ),
      ],
    );
  }
}
