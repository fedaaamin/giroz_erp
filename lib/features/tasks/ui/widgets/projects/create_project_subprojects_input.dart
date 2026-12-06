import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_subproject_editor_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_subproject_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateProjectSubprojectsInput extends StatelessWidget {
  const CreateProjectSubprojectsInput({
    super.key,
    required this.subProjects,
    required this.lookup,
    required this.onChanged,
  });

  final List<CreateTaskProjectNestedRequest> subProjects;
  final TaskProjectFiltersLookup lookup;
  final ValueChanged<List<CreateTaskProjectNestedRequest>> onChanged;

  Future<void> _add(BuildContext context) async {
    final created = await showCreateProjectSubprojectEditor(
      context: context,
      lookup: lookup,
    );
    if (created == null) return;
    onChanged([...subProjects, created]);
  }

  Future<void> _edit(BuildContext context, int index) async {
    final updated = await showCreateProjectSubprojectEditor(
      context: context,
      lookup: lookup,
      initial: subProjects[index],
    );
    if (updated == null) return;
    onChanged([
      for (var i = 0; i < subProjects.length; i++)
        if (i == index) updated else subProjects[i],
    ]);
  }

  void _remove(int index) {
    onChanged([
      for (var i = 0; i < subProjects.length; i++)
        if (i != index) subProjects[i],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ProjectDetailsSectionLabel(label: l10n.subprojects),
            ),
            TextButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.add),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary,
              ),
            ),
          ],
        ),
        if (subProjects.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (var index = 0; index < subProjects.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            CreateProjectSubprojectTile(
              subProject: subProjects[index],
              onEdit: () => _edit(context, index),
              onRemove: () => _remove(index),
            ),
          ],
        ],
      ],
    );
  }
}
