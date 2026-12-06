import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_subproject_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectDetailsSubprojectsSection extends StatelessWidget {
  const ProjectDetailsSubprojectsSection({
    super.key,
    required this.subProjects,
    required this.onOpenSubproject,
  });

  final List<TaskProject> subProjects;
  final ValueChanged<TaskProject> onOpenSubproject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectDetailsSectionLabel(label: l10n.subprojects),
        const SizedBox(height: 10),
        if (subProjects.isEmpty)
          Text(
            l10n.noSubprojects,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          )
        else ...[
          for (var index = 0; index < subProjects.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            ProjectDetailsSubprojectTile(
              project: subProjects[index],
              onOpen: () => onOpenSubproject(subProjects[index]),
            ),
          ],
        ],
      ],
    );
  }
}
