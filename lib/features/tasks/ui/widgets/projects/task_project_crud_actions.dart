import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<bool> editTaskProject({
  required BuildContext context,
  required TaskProject project,
}) async {
  final cubit = context.read<TasksProjectsCubit>();
  var editing = project;

  try {
    editing = await sl<TasksProjectsRepository>().getProject(project.id);
  } catch (_) {
    // Fall back to list row data when detail fetch fails.
  }
  if (!context.mounted) return false;

  final parentOptions = [
    for (final root in cubit.state.roots)
      if (root.id != editing.id) root,
  ];

  final updated = await showCreateProjectSheet(
    context: context,
    parentOptions: parentOptions,
    editingProject: editing,
  );
  if (updated != true || !context.mounted) return false;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).projectUpdated)),
  );
  return true;
}

Future<bool> deleteTaskProject({
  required BuildContext context,
  required TaskProject project,
}) async {
  final l10n = AppLocalizations.of(context);
  final title = project.title.isEmpty ? l10n.projects : project.title;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.confirmDeleteProject(title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return false;

  final ok = await context.read<TasksProjectsCubit>().deleteProject(project);
  if (!context.mounted) return false;

  if (!ok) {
    final message = context.read<TasksProjectsCubit>().state.errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Failed to delete project')),
    );
    return false;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.projectDeleted)),
  );
  return true;
}
