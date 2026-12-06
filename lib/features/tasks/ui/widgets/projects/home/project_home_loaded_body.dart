import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_home_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_subprojects_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_dashboard_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_facts_block.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hero.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_pipeline.dart';

class ProjectHomeLoadedBody extends StatelessWidget {
  const ProjectHomeLoadedBody({
    super.key,
    required this.state,
    required this.onOpenSubproject,
    required this.onOpenStatusFilter,
    required this.onOpenByUsersFilter,
    required this.onRefresh,
    this.refreshing = false,
    this.onEditProject,
    this.onDeleteProject,
  });

  final ProjectHomeState state;
  final ValueChanged<TaskProject> onOpenSubproject;
  final VoidCallback onOpenStatusFilter;
  final VoidCallback onOpenByUsersFilter;
  final Future<void> Function() onRefresh;
  final bool refreshing;
  final VoidCallback? onEditProject;
  final VoidCallback? onDeleteProject;

  @override
  Widget build(BuildContext context) {
    final project = state.project;
    if (project == null) return const SizedBox.shrink();

    return AppPullRefresh(
      refreshing: refreshing,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          ProjectHomeHero(
            project: project,
            onEdit: onEditProject,
            onDelete: onDeleteProject,
          ),
          const SizedBox(height: 14),
          ProjectHomePipeline(
            startLabel: state.startStatusLabel,
            endLabel: state.endStatusLabel,
          ),
          const SizedBox(height: 14),
          ProjectHomeFactsBlock(
            statusLabels: state.statusLabels,
            departmentLabels: state.departmentLabels,
            userLabels: state.userLabels,
          ),
          const SizedBox(height: 14),
          ProjectHomeDashboardSection(
            items: state.statusData,
            isLoading: state.statusDataLoading,
            onOpenFilter: onOpenStatusFilter,
          ),
          const SizedBox(height: 14),
          ProjectHomeByUsersSection(
            users: state.statusDataByUsers,
            isLoading: state.byUsersLoading,
            onOpenFilter: onOpenByUsersFilter,
          ),
          if (project.canAddSub) ...[
            const SizedBox(height: 18),
            ProjectDetailsSubprojectsSection(
              subProjects: project.subProjects,
              onOpenSubproject: onOpenSubproject,
            ),
          ],
        ],
      ),
    );
  }
}
