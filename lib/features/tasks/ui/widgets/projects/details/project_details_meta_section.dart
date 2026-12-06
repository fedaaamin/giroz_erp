import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_chip_wrap.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_meta_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/details/project_details_section_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectDetailsMetaSection extends StatelessWidget {
  const ProjectDetailsMetaSection({super.key, required this.state});

  final ProjectDetailsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
            : Colors.white.withValues(alpha: 0.92),
        border: Border.all(
          color: isDark
              ? scheme.outline.withValues(alpha: 0.28)
              : const Color(0xFFE8EEF8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProjectDetailsMetaRow(
            label: l10n.startStatus,
            value: state.startStatusLabel,
          ),
          if (state.startStatusLabel.isNotEmpty &&
              state.endStatusLabel.isNotEmpty)
            const SizedBox(height: 14),
          ProjectDetailsMetaRow(
            label: l10n.endStatus,
            value: state.endStatusLabel,
          ),
          if (state.statusLabels.isNotEmpty) ...[
            const SizedBox(height: 14),
            ProjectDetailsSectionLabel(label: l10n.taskStatuses),
            const SizedBox(height: 8),
            ProjectDetailsChipWrap(labels: state.statusLabels),
          ],
          if (state.departmentLabels.isNotEmpty) ...[
            const SizedBox(height: 14),
            ProjectDetailsSectionLabel(label: l10n.department),
            const SizedBox(height: 8),
            ProjectDetailsChipWrap(labels: state.departmentLabels),
          ],
          if (state.userLabels.isNotEmpty) ...[
            const SizedBox(height: 14),
            ProjectDetailsSectionLabel(label: l10n.projectMembers),
            const SizedBox(height: 8),
            ProjectDetailsChipWrap(labels: state.userLabels),
          ],
        ],
      ),
    );
  }
}
