import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_search_filters.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_state.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';

class GlobalAllTasksBody extends StatelessWidget {
  const GlobalAllTasksBody({
    super.key,
    required this.filters,
    this.onEdit,
    this.onChangeStatus,
    this.onAssignUsers,
    this.onDelete,
    this.onOpenTask,
  });

  final TasksSearchFilters filters;
  final ValueChanged<BoardTask>? onEdit;
  final ValueChanged<BoardTask>? onChangeStatus;
  final ValueChanged<BoardTask>? onAssignUsers;
  final ValueChanged<BoardTask>? onDelete;
  final Future<void> Function(BoardTask task)? onOpenTask;

  Future<void> _reload(BuildContext context) {
    return context.read<TasksListCubit>().reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksListCubit, TasksListState>(
      buildWhen: (previous, next) =>
          previous.status != next.status ||
          previous.tasks != next.tasks ||
          previous.statuses != next.statuses ||
          previous.hasNextPage != next.hasNextPage ||
          previous.isLoadingMore != next.isLoadingMore ||
          previous.errorMessage != next.errorMessage,
      builder: (context, state) {
        final showInitialLoader =
            state.status == TasksListStatus.initial ||
            (state.isLoading && state.tasks.isEmpty && !state.hasError);

        if (showInitialLoader) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.hasError && state.tasks.isEmpty) {
          return AppPullRefresh(
            onRefresh: () => _reload(context),
            refreshing: state.isLoading,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 80),
                Text(
                  state.errorMessage ?? 'Failed to load tasks',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return AllTasksScreen(
          tasks: filters.apply(state.tasks),
          statuses: state.statuses,
          statusesTotalCount: state.statusesTotalCount,
          onEdit: onEdit,
          onChangeStatus: onChangeStatus,
          onAssignUsers: onAssignUsers,
          onDelete: onDelete,
          onOpenTask: onOpenTask,
          refreshing: state.isLoading && !state.isLoadingMore,
          loadingMore: state.isLoadingMore,
          hasMore: state.hasNextPage,
          onRefresh: () => _reload(context),
          onLoadMore: () => context.read<TasksListCubit>().loadMore(),
        );
      },
    );
  }
}
