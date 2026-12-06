import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_header.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_meta_section.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_subprojects_section.dart';

class ProjectDetailsLoadedBody extends StatelessWidget {
  const ProjectDetailsLoadedBody({
    super.key,
    required this.state,
    required this.onOpenSubproject,
  });

  final ProjectDetailsState state;
  final ValueChanged<TaskProject> onOpenSubproject;

  @override
  Widget build(BuildContext context) {
    final project = state.project;
    if (project == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        ProjectDetailsHeader(project: project),
        const SizedBox(height: 14),
        ProjectDetailsMetaSection(state: state),
        if (project.canAddSub) ...[
          const SizedBox(height: 18),
          ProjectDetailsSubprojectsSection(
            subProjects: project.subProjects,
            onOpenSubproject: onOpenSubproject,
          ),
        ],
      ],
    );
  }
}
