import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/assignments_cubit.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/projects_cubit.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/tasks_cubit.dart';
import 'package:giroz_erp/features/task_manager/presentation/pages/assignments_page.dart';
import 'package:giroz_erp/features/task_manager/presentation/pages/projects_page.dart';
import 'package:giroz_erp/features/task_manager/presentation/pages/tasks_page.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskManagerHubPage extends StatelessWidget {
  const TaskManagerHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: onBack == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: onBack,
                ),
          title: Text(l10n.taskManager),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.tasks),
              Tab(text: l10n.projects),
              Tab(text: l10n.assignments),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) => sl<TasksCubit>()..load(),
              child: const TasksPage(),
            ),
            BlocProvider(
              create: (_) => sl<ProjectsCubit>()..load(),
              child: const ProjectsPage(),
            ),
            BlocProvider(
              create: (_) => sl<AssignmentsCubit>()..load(),
              child: const AssignmentsPage(),
            ),
          ],
        ),
      ),
    );
  }
}
