import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/tasks_search_filters.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_list_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_list_state.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';

class ProjectScopedAllTasksBody extends StatelessWidget {
  const ProjectScopedAllTasksBody({
    super.key,
    required this.filters,
    this.onAdd,
    this.onEdit,
    this.onChangeStatus,
    this.onAssignUsers,
    this.onDelete,
    this.onOpenTask,
  });

  final TasksSearchFilters filters;
  final VoidCallback? onAdd;
  final ValueChanged<BoardTask>? onEdit;
  final ValueChanged<BoardTask>? onChangeStatus;
  final ValueChanged<BoardTask>? onAssignUsers;
  final ValueChanged<BoardTask>? onDelete;
  final Future<void> Function(BoardTask task)? onOpenTask;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksListCubit, TasksListState>(
      builder: (context, state) {
        if (state.isLoading || state.status == TasksListStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError) {
          return Center(
            child: Text(
              state.errorMessage ?? 'Failed to load tasks',
              textAlign: TextAlign.center,
            ),
          );
        }
        return AllTasksScreen(
          tasks: filters.apply(state.tasks),
          onAdd: onAdd,
          onEdit: onEdit,
          onChangeStatus: onChangeStatus,
          onAssignUsers: onAssignUsers,
          onDelete: onDelete,
          onOpenTask: onOpenTask,
        );
      },
    );
  }
}
