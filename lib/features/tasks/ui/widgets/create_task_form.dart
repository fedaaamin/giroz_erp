import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_assignees_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_date_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_dropdown_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_field_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_section_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateTaskForm extends StatelessWidget {
  const CreateTaskForm({
    super.key,
    required this.formKey,
    required this.titleCtrl,
    required this.pathCtrl,
    required this.descCtrl,
    required this.estimateCtrl,
    required this.status,
    required this.priority,
    required this.startDateText,
    required this.startTimeText,
    required this.dueDateText,
    required this.dueTimeText,
    required this.assignees,
    required this.assigneePool,
    required this.onStatus,
    required this.onPriority,
    required this.onPickStart,
    required this.onPickDue,
    required this.onAssignee,
    this.statusOptions = const [],
    this.priorityOptions = const [],
    this.userOptions = const [],
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleCtrl;
  final TextEditingController pathCtrl;
  final TextEditingController descCtrl;
  final TextEditingController estimateCtrl;
  final String status;
  final String priority;
  final String startDateText;
  final String startTimeText;
  final String dueDateText;
  final String dueTimeText;
  final Set<String> assignees;
  final List<String> assigneePool;
  final ValueChanged<String> onStatus;
  final ValueChanged<String> onPriority;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final void Function(String user, bool selected) onAssignee;
  final List<TaskProjectLookupOption> statusOptions;
  final List<TaskProjectLookupOption> priorityOptions;
  final List<TaskProjectLookupOption> userOptions;

  bool get _usesLookup =>
      statusOptions.isNotEmpty ||
      priorityOptions.isNotEmpty ||
      userOptions.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CreateTaskSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CreateTaskFieldLabel(l10n.titleLabel),
                const SizedBox(height: 8),
                TextFormField(
                  controller: titleCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: createTaskFieldDeco(
                    context,
                    hint: l10n.titleExampleHint,
                    prefixIcon: const Icon(Icons.edit_note_rounded, size: 22),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                      ? l10n.required
                      : null,
                ),
                if (!_usesLookup) ...[
                  const SizedBox(height: 16),
                  CreateTaskFieldLabel(l10n.categoryPath),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: pathCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: createTaskFieldDeco(
                      context,
                      hint: l10n.categoryPathHint,
                      prefixIcon: const Icon(
                        Icons.account_tree_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                CreateTaskFieldLabel(l10n.descriptionLabel),
                const SizedBox(height: 8),
                TextFormField(
                  controller: descCtrl,
                  maxLines: 4,
                  decoration: createTaskFieldDeco(
                    context,
                    hint: l10n.addDescription,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CreateTaskSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: statusOptions.isNotEmpty
                          ? CreateTaskDropdownField.fromLookup(
                              label: l10n.taskStatus,
                              value: status,
                              options: statusOptions,
                              onChanged: onStatus,
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? l10n.required
                                  : null,
                            )
                          : CreateTaskDropdownField(
                              label: l10n.taskStatus,
                              value: status,
                              onChanged: onStatus,
                              items: [
                                DropdownMenuItem(
                                  value: 'TODO',
                                  child: Text(l10n.statusTodo),
                                ),
                                DropdownMenuItem(
                                  value: 'IN PROGRESS',
                                  child: Text(l10n.inProgress),
                                ),
                                DropdownMenuItem(
                                  value: 'PENDING',
                                  child: Text(l10n.pending),
                                ),
                                DropdownMenuItem(
                                  value: 'DONE',
                                  child: Text(l10n.statusDone),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: priorityOptions.isNotEmpty
                          ? CreateTaskDropdownField.fromLookup(
                              label: l10n.taskPriority,
                              value: priority,
                              options: priorityOptions,
                              onChanged: onPriority,
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? l10n.required
                                  : null,
                            )
                          : CreateTaskDropdownField(
                              label: l10n.taskPriority,
                              value: priority,
                              onChanged: onPriority,
                              items: [
                                DropdownMenuItem(
                                  value: 'Low',
                                  child: Text(l10n.low),
                                ),
                                DropdownMenuItem(
                                  value: 'Medium',
                                  child: Text(l10n.medium),
                                ),
                                DropdownMenuItem(
                                  value: 'High',
                                  child: Text(l10n.high),
                                ),
                                DropdownMenuItem(
                                  value: 'Urgent',
                                  child: Text(l10n.urgent),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CreateTaskDateField(
                  label: l10n.startDate,
                  dateText: startDateText,
                  timeText: startTimeText,
                  onTap: onPickStart,
                ),
                const SizedBox(height: 12),
                CreateTaskDateField(
                  label: l10n.dueDate,
                  dateText: dueDateText,
                  timeText: dueTimeText,
                  onTap: onPickDue,
                ),
                const SizedBox(height: 16),
                CreateTaskFieldLabel(l10n.timeEstimate),
                const SizedBox(height: 8),
                TextFormField(
                  controller: estimateCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: createTaskFieldDeco(
                    context,
                    hint: l10n.emptyHint,
                    prefixIcon: const Icon(Icons.timer_outlined, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CreateTaskSectionCard(
            child: CreateTaskAssigneesField(
              label: l10n.assignedTo,
              assignees: assignees,
              onAssignee: onAssignee,
              userOptions: userOptions,
              assigneePool: assigneePool,
            ),
          ),
        ],
      ),
    );
  }
}
