import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_list_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Subprojects list; pops [TaskProject] when a project is opened.
class TasksSubprojectsPage extends StatelessWidget {
  const TasksSubprojectsPage({super.key, required this.parent});

  final TaskProject parent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = parent.title.isEmpty
        ? AppLocalizations.of(context).projects
        : parent.title;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ),
        body: BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
          builder: (context, state) {
            return TasksProjectsListBody(
              projects: state.childrenOf(parent.id),
              onOpenProject: (project) => Navigator.of(context).pop(project),
            );
          },
        ),
      ),
    );
  }
}
