import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_error_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_loaded_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_loading_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectDetailsPage extends StatelessWidget {
  const ProjectDetailsPage({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProjectDetailsCubit>()..load(projectId),
      child: ProjectDetailsView(projectId: projectId),
    );
  }
}

class ProjectDetailsView extends StatelessWidget {
  const ProjectDetailsView({super.key, required this.projectId});

  final int projectId;

  void _openSubproject(BuildContext context, TaskProject project) {
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => ProjectDetailsPage(projectId: project.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: BlocBuilder<ProjectDetailsCubit, ProjectDetailsState>(
            buildWhen: (previous, current) =>
                previous.project?.title != current.project?.title,
            builder: (context, state) {
              final title = state.project?.title.trim() ?? '';
              return Text(
                title.isEmpty ? l10n.projectDetails : title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              );
            },
          ),
        ),
        body: BlocBuilder<ProjectDetailsCubit, ProjectDetailsState>(
          builder: (context, state) {
            if (state.isLoading ||
                state.status == ProjectDetailsStatus.initial) {
              return const ProjectDetailsLoadingBody();
            }
            if (state.hasError) {
              return ProjectDetailsErrorBody(
                message: state.errorMessage ?? l10n.projectDetails,
                onRetry: () =>
                    context.read<ProjectDetailsCubit>().load(projectId),
              );
            }
            return ProjectDetailsLoadedBody(
              state: state,
              onOpenSubproject: (project) => _openSubproject(context, project),
            );
          },
        ),
      ),
    );
  }
}
