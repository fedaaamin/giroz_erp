import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_fact_chips.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_section_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeFactsBlock extends StatelessWidget {
  const ProjectHomeFactsBlock({
    super.key,
    required this.statusLabels,
    required this.departmentLabels,
    required this.userLabels,
  });

  final List<String> statusLabels;
  final List<String> departmentLabels;
  final List<String> userLabels;

  @override
  Widget build(BuildContext context) {
    if (statusLabels.isEmpty &&
        departmentLabels.isEmpty &&
        userLabels.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    return ProjectHomePanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (statusLabels.isNotEmpty) ...[
            ProjectHomeSectionTitle(title: l10n.taskStatuses),
            const SizedBox(height: 10),
            ProjectHomeFactChips(
              labels: statusLabels,
              accent: AppColors.secondary,
            ),
          ],
          if (departmentLabels.isNotEmpty) ...[
            if (statusLabels.isNotEmpty) const SizedBox(height: 16),
            ProjectHomeSectionTitle(title: l10n.department),
            const SizedBox(height: 10),
            ProjectHomeFactChips(
              labels: departmentLabels,
              accent: AppColors.accentGreen,
            ),
          ],
          if (userLabels.isNotEmpty) ...[
            if (statusLabels.isNotEmpty || departmentLabels.isNotEmpty)
              const SizedBox(height: 16),
            ProjectHomeSectionTitle(title: l10n.projectMembers),
            const SizedBox(height: 10),
            ProjectHomeFactChips(
              labels: userLabels,
              accent: AppColors.accentAmber,
            ),
          ],
        ],
      ),
    );
  }
}
