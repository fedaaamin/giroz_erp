import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_section_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_subtask_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateTaskSubtasksInput extends StatelessWidget {
  const CreateTaskSubtasksInput({
    super.key,
    required this.subTasks,
    required this.projectId,
    required this.lookup,
    required this.projectStatusIds,
    required this.onChanged,
    this.defaultStatusId,
  });

  final List<UpdateSubTaskRequest> subTasks;
  final int projectId;
  final TaskProjectFiltersLookup lookup;
  final List<int> projectStatusIds;
  final int? defaultStatusId;
  final ValueChanged<List<UpdateSubTaskRequest>> onChanged;

  Future<void> _add(BuildContext context) async {
    final request = await CreateTaskDialog.showForProject(
      context,
      projectId: projectId,
      lookup: lookup,
      projectStatusIds: projectStatusIds,
      defaultStatusId: defaultStatusId,
      allowNestedSubtasks: false,
    );
    if (request == null) return;
    onChanged([
      ...subTasks,
      _toSubTask(request),
    ]);
  }

  Future<void> _edit(BuildContext context, int index) async {
    final current = subTasks[index];
    final request = await CreateTaskDialog.showForProject(
      context,
      projectId: projectId,
      lookup: lookup,
      projectStatusIds: projectStatusIds,
      defaultStatusId: current.statusId == 0
          ? defaultStatusId
          : current.statusId,
      allowNestedSubtasks: false,
      initial: UpdateTaskRequest(
        title: current.title,
        description: current.description,
        type: current.type,
        priority: current.priority,
        startDate: current.startDate,
        dueDate: current.dueDate,
        timeEstimate: current.timeEstimate,
        projectId: projectId,
        statusId: current.statusId,
        assigneeUserIds: current.assigneeUserIds,
      ),
    );
    if (request == null) return;
    onChanged([
      for (var i = 0; i < subTasks.length; i++)
        if (i == index) _toSubTask(request) else subTasks[i],
    ]);
  }

  void _delete(int index) {
    onChanged([
      for (var i = 0; i < subTasks.length; i++)
        if (i != index) subTasks[i],
    ]);
  }

  UpdateSubTaskRequest _toSubTask(UpdateTaskRequest request) {
    return UpdateSubTaskRequest(
      title: request.title,
      description: request.description,
      type: request.type,
      priority: request.priority,
      startDate: request.startDate,
      dueDate: request.dueDate,
      timeEstimate: request.timeEstimate,
      statusId: request.statusId,
      assigneeUserIds: request.assigneeUserIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CreateTaskSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.subtasks,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.subtasks,
                onPressed: () => _add(context),
                icon: const Icon(
                  Icons.account_tree_outlined,
                  color: AppColors.secondary,
                ),
              ),
              IconButton(
                tooltip: l10n.createTask,
                onPressed: () => _add(context),
                icon: const Icon(
                  Icons.add_rounded,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          if (subTasks.isEmpty)
            Text(
              l10n.noSubtasks,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (var index = 0; index < subTasks.length; index++) ...[
              if (index > 0) const SizedBox(height: 8),
              CreateTaskSubtaskTile(
                subTask: subTasks[index],
                onEdit: () => _edit(context, index),
                onDelete: () => _delete(index),
              ),
            ],
        ],
      ),
    );
  }
}
