import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_expandable_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_empty.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksProjectsListBody extends StatefulWidget {
  const TasksProjectsListBody({
    super.key,
    required this.projects,
    required this.onOpenProject,
  });

  final List<TaskProject> projects;
  final ValueChanged<TaskProject> onOpenProject;

  @override
  State<TasksProjectsListBody> createState() => _TasksProjectsListBodyState();
}

class _TasksProjectsListBodyState extends State<TasksProjectsListBody> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;
    context.read<TasksProjectsCubit>().loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
      builder: (context, state) {
        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError && state.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? l10n.errorGeneric),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<TasksProjectsCubit>().load(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          );
        }
        if (widget.projects.isEmpty) {
          return AppPullRefresh(
            onRefresh: () => context.read<TasksProjectsCubit>().refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                TasksProjectsEmpty(),
              ],
            ),
          );
        }

        return AppPullRefresh(
          onRefresh: () => context.read<TasksProjectsCubit>().refresh(),
          child: ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
            itemCount: widget.projects.length + (state.loadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index >= widget.projects.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final project = widget.projects[index];
              return TaskProjectExpandableItem(
                project: project,
                onOpenProject: widget.onOpenProject,
              );
            },
          ),
        );
      },
    );
  }
}
