import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_deco.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_field_label.dart';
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
    required this.startLabel,
    required this.dueLabel,
    required this.assignees,
    required this.assigneePool,
    required this.onStatus,
    required this.onPriority,
    required this.onPickStart,
    required this.onPickDue,
    required this.onAssignee,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleCtrl;
  final TextEditingController pathCtrl;
  final TextEditingController descCtrl;
  final TextEditingController estimateCtrl;
  final String status;
  final String priority;
  final String startLabel;
  final String dueLabel;
  final Set<String> assignees;
  final List<String> assigneePool;
  final ValueChanged<String> onStatus;
  final ValueChanged<String> onPriority;
  final VoidCallback onPickStart;
  final VoidCallback onPickDue;
  final void Function(String user, bool selected) onAssignee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CreateTaskFieldLabel(l10n.titleLabel),
          const SizedBox(height: 6),
          TextFormField(
            controller: titleCtrl,
            decoration: createTaskFieldDeco(
              context,
              hint: l10n.titleExampleHint,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l10n.required : null,
          ),
          const SizedBox(height: 16),
          CreateTaskFieldLabel(l10n.categoryPath),
          const SizedBox(height: 6),
          TextFormField(
            controller: pathCtrl,
            decoration: createTaskFieldDeco(
              context,
              hint: l10n.categoryPathHint,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CreateTaskFieldLabel(l10n.taskStatus),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: status,
                      decoration: createTaskFieldDeco(context),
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
                      onChanged: (v) {
                        if (v != null) onStatus(v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CreateTaskFieldLabel(l10n.taskPriority),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: priority,
                      decoration: createTaskFieldDeco(context),
                      items: [
                        DropdownMenuItem(value: 'Low', child: Text(l10n.low)),
                        DropdownMenuItem(
                          value: 'Medium',
                          child: Text(l10n.medium),
                        ),
                        DropdownMenuItem(value: 'High', child: Text(l10n.high)),
                        DropdownMenuItem(
                          value: 'Urgent',
                          child: Text(l10n.urgent),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) onPriority(v);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CreateTaskFieldLabel(l10n.startDate),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: onPickStart,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: createTaskFieldDeco(context),
                        child: Text(
                          startLabel,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CreateTaskFieldLabel(l10n.dueDate),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: onPickDue,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: createTaskFieldDeco(context),
                        child: Text(
                          dueLabel,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CreateTaskFieldLabel(l10n.assignedTo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final user in assigneePool)
                FilterChip(
                  label: Text(TaskAssignees.label(context, user)),
                  selected: assignees.contains(user),
                  onSelected: (v) => onAssignee(user, v),
                ),
            ],
          ),
          const SizedBox(height: 16),
          CreateTaskFieldLabel(l10n.timeEstimate),
          const SizedBox(height: 6),
          TextFormField(
            controller: estimateCtrl,
            decoration: createTaskFieldDeco(context, hint: l10n.emptyHint),
          ),
          const SizedBox(height: 16),
          CreateTaskFieldLabel(l10n.descriptionLabel),
          const SizedBox(height: 6),
          TextFormField(
            controller: descCtrl,
            maxLines: 4,
            decoration: createTaskFieldDeco(context, hint: l10n.addDescription),
          ),
        ],
      ),
    );
  }
}
