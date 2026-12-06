import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_pipeline_node.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomePipeline extends StatelessWidget {
  const ProjectHomePipeline({
    super.key,
    required this.startLabel,
    required this.endLabel,
  });

  final String startLabel;
  final String endLabel;

  @override
  Widget build(BuildContext context) {
    if (startLabel.isEmpty && endLabel.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ProjectHomePanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: ProjectHomePipelineNode(
              caption: l10n.startStatus,
              value: startLabel.isEmpty ? '—' : startLabel,
              accent: AppColors.accentAmber,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: ProjectHomePipelineNode(
              caption: l10n.endStatus,
              value: endLabel.isEmpty ? '—' : endLabel,
              accent: AppColors.accentGreen,
            ),
          ),
        ],
      ),
    );
  }
}
