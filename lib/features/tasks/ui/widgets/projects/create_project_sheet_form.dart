import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_multi_option_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_option_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_subprojects_input.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateProjectSheetForm extends StatelessWidget {
  const CreateProjectSheetForm({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.descriptionController,
    required this.startStatusId,
    required this.endStatusId,
    required this.departmentIds,
    required this.statusIds,
    required this.subProjects,
    required this.lookup,
    required this.submitting,
    required this.onStartStatusChanged,
    required this.onEndStatusChanged,
    required this.onToggleDepartment,
    required this.onToggleStatus,
    required this.onSubProjectsChanged,
    required this.onSubmit,
    this.showSubprojects = true,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final String startStatusId;
  final String endStatusId;
  final Set<String> departmentIds;
  final Set<String> statusIds;
  final List<CreateTaskProjectNestedRequest> subProjects;
  final TaskProjectFiltersLookup lookup;
  final bool submitting;
  final ValueChanged<String> onStartStatusChanged;
  final ValueChanged<String> onEndStatusChanged;
  final ValueChanged<String> onToggleDepartment;
  final ValueChanged<String> onToggleStatus;
  final ValueChanged<List<CreateTaskProjectNestedRequest>> onSubProjectsChanged;
  final VoidCallback onSubmit;
  final bool showSubprojects;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: formKey,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          CreateProjectTextField(
            label: l10n.titleLabel,
            controller: titleController,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.requiredField;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          CreateProjectTextField(
            label: l10n.description,
            controller: descriptionController,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: 14),
          CreateProjectOptionDropdown(
            label: l10n.startStatus,
            options: lookup.statuses,
            value: startStatusId,
            noneLabel: l10n.noneSelected,
            onChanged: onStartStatusChanged,
          ),
          const SizedBox(height: 14),
          CreateProjectOptionDropdown(
            label: l10n.endStatus,
            options: lookup.statuses,
            value: endStatusId,
            noneLabel: l10n.noneSelected,
            onChanged: onEndStatusChanged,
          ),
          const SizedBox(height: 14),
          CreateProjectMultiOptionDropdown(
            label: l10n.department,
            options: lookup.departments,
            selectedValues: departmentIds,
            noneLabel: l10n.noneSelected,
            onToggle: onToggleDepartment,
          ),
          const SizedBox(height: 14),
          CreateProjectMultiOptionDropdown(
            label: l10n.taskStatuses,
            options: lookup.statuses,
            selectedValues: statusIds,
            noneLabel: l10n.noneSelected,
            onToggle: onToggleStatus,
          ),
          if (showSubprojects) ...[
            const SizedBox(height: 14),
            CreateProjectSubprojectsInput(
              subProjects: subProjects,
              lookup: lookup,
              onChanged: onSubProjectsChanged,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: submitting ? null : onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              minimumSize: const Size.fromHeight(48),
            ),
            child: submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
