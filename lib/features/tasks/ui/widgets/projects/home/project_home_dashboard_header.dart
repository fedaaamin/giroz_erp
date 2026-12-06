import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_section_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeDashboardHeader extends StatelessWidget {
  const ProjectHomeDashboardHeader({
    super.key,
    required this.showCircleChart,
    required this.onToggleChart,
    required this.onOpenFilter,
  });

  final bool showCircleChart;
  final VoidCallback onToggleChart;
  final VoidCallback onOpenFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? scheme.onSurface : AppColors.secondary;

    return ProjectHomeSectionTitle(
      title: l10n.tasksByStatus,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: showCircleChart
                ? l10n.tasksByStatus
                : l10n.hrDashboardPieChart,
            onPressed: onToggleChart,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.secondary.withValues(
                alpha: showCircleChart
                    ? (isDark ? 0.35 : 0.18)
                    : (isDark ? 0.16 : 0.08),
              ),
              foregroundColor: accent,
            ),
            icon: Icon(
              showCircleChart
                  ? Icons.view_list_rounded
                  : Icons.pie_chart_outline_rounded,
            ),
          ),
          IconButton(
            tooltip: l10n.filter,
            onPressed: onOpenFilter,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.secondary.withValues(
                alpha: isDark ? 0.16 : 0.08,
              ),
              foregroundColor: accent,
            ),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}
