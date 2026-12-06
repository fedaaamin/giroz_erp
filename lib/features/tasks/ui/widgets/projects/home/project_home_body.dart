import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_home_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_home_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_error_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_loading_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_filter_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_loaded_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_crud_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeBody extends StatelessWidget {
  const ProjectHomeBody({
    super.key,
    required this.projectId,
    required this.onOpenSubproject,
    this.onProjectDeleted,
    this.onProjectUpdated,
  });

  final int projectId;
  final ValueChanged<TaskProject> onOpenSubproject;
  final VoidCallback? onProjectDeleted;
  final ValueChanged<TaskProject>? onProjectUpdated;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey<int>(projectId),
      create: (_) => sl<ProjectHomeCubit>()..load(projectId),
      child: ProjectHomeView(
        onOpenSubproject: onOpenSubproject,
        onProjectDeleted: onProjectDeleted,
        onProjectUpdated: onProjectUpdated,
      ),
    );
  }
}

class ProjectHomeView extends StatelessWidget {
  const ProjectHomeView({
    super.key,
    required this.onOpenSubproject,
    this.onProjectDeleted,
    this.onProjectUpdated,
  });

  final ValueChanged<TaskProject> onOpenSubproject;
  final VoidCallback? onProjectDeleted;
  final ValueChanged<TaskProject>? onProjectUpdated;

  Future<void> _openStatusFilter(BuildContext context) async {
    final cubit = context.read<ProjectHomeCubit>();
    final l10n = AppLocalizations.of(context);
    await cubit.loadFiltersLookup();
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showProjectHomeFilterSheet(
      context: context,
      filter: state.statusFilter,
      lookup: state.lookup,
      title: l10n.tasksByStatus,
      showStatuses: true,
      showUsers: false,
    );
    if (result == null || !context.mounted) return;
    await cubit.applyStatusFilter(result);
  }

  Future<void> _openByUsersFilter(BuildContext context) async {
    final cubit = context.read<ProjectHomeCubit>();
    final l10n = AppLocalizations.of(context);
    await cubit.loadFiltersLookup();
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showProjectHomeFilterSheet(
      context: context,
      filter: state.byUsersFilter,
      lookup: state.lookup,
      title: l10n.statusByUsers,
      showStatuses: true,
      showUsers: true,
    );
    if (result == null || !context.mounted) return;
    await cubit.applyByUsersFilter(result);
  }

  Future<void> _editProject(BuildContext context, TaskProject project) async {
    final ok = await editTaskProject(context: context, project: project);
    if (!ok || !context.mounted) return;

    final homeCubit = context.read<ProjectHomeCubit>();
    await homeCubit.load(project.id);
    if (!context.mounted) return;

    final updated = homeCubit.state.project;
    if (updated != null) {
      onProjectUpdated?.call(updated);
    }
  }

  Future<void> _deleteProject(BuildContext context, TaskProject project) async {
    final ok = await deleteTaskProject(context: context, project: project);
    if (!ok || !context.mounted) return;
    onProjectDeleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final claims = context.watch<ClaimsCubit>();
    final canEdit = claims.allows(GirozClaim.taskmanagementprojectedit);
    final canDelete = claims.allows(GirozClaim.taskmanagementprojectdelete);

    return BlocBuilder<ProjectHomeCubit, ProjectHomeState>(
      builder: (context, state) {
        final showInitialLoader =
            state.status == ProjectHomeStatus.initial ||
            (state.isLoading && state.project == null && !state.hasError);
        if (showInitialLoader) {
          return const ProjectDetailsLoadingBody();
        }
        if (state.hasError && state.project == null) {
          return AppPullRefresh(
            onRefresh: () =>
                context.read<ProjectHomeCubit>().load(state.projectId),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ProjectDetailsErrorBody(
                  message: state.errorMessage ?? l10n.projectDetails,
                  onRetry: () =>
                      context.read<ProjectHomeCubit>().load(state.projectId),
                ),
              ],
            ),
          );
        }

        final project = state.project;
        return ProjectHomeLoadedBody(
          state: state,
          onOpenSubproject: onOpenSubproject,
          onOpenStatusFilter: () => _openStatusFilter(context),
          onOpenByUsersFilter: () => _openByUsersFilter(context),
          refreshing: state.isLoading,
          onRefresh: () =>
              context.read<ProjectHomeCubit>().load(state.projectId),
          onEditProject: canEdit && project != null
              ? () => _editProject(context, project)
              : null,
          onDeleteProject: canDelete && project != null
              ? () => _deleteProject(context, project)
              : null,
        );
      },
    );
  }
}
