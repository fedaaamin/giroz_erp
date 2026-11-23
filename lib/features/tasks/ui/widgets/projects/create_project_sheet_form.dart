import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_option_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_parent_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_status_chips.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_subprojects_input.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateProjectSheetForm extends StatelessWidget {
  const CreateProjectSheetForm({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.descriptionController,
    required this.parentOptions,
    required this.parentProjectId,
    required this.startStatusId,
    required this.endStatusId,
    required this.departmentId,
    required this.statusIds,
    required this.subProjects,
    required this.lookup,
    required this.submitting,
    required this.onParentChanged,
    required this.onStartStatusChanged,
    required this.onEndStatusChanged,
    required this.onDepartmentChanged,
    required this.onToggleStatus,
    required this.onSubProjectsChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final List<TaskProject> parentOptions;
  final int? parentProjectId;
  final String startStatusId;
  final String endStatusId;
  final String departmentId;
  final Set<String> statusIds;
  final List<String> subProjects;
  final TaskProjectFiltersLookup lookup;
  final bool submitting;
  final ValueChanged<int?> onParentChanged;
  final ValueChanged<String> onStartStatusChanged;
  final ValueChanged<String> onEndStatusChanged;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onToggleStatus;
  final ValueChanged<List<String>> onSubProjectsChanged;
  final VoidCallback onSubmit;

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
          CreateProjectParentDropdown(
            label: l10n.parentProject,
            noneLabel: l10n.noParentProject,
            projects: parentOptions,
            value: parentProjectId,
            onChanged: onParentChanged,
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
          CreateProjectOptionDropdown(
            label: l10n.department,
            options: lookup.departments,
            value: departmentId,
            noneLabel: l10n.noneSelected,
            onChanged: onDepartmentChanged,
          ),
          const SizedBox(height: 14),
          CreateProjectStatusChips(
            label: l10n.taskStatuses,
            options: lookup.statuses,
            selectedValues: statusIds,
            onToggle: onToggleStatus,
          ),
          const SizedBox(height: 14),
          CreateProjectSubprojectsInput(
            names: subProjects,
            onChanged: onSubProjectsChanged,
          ),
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
