import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hex_color.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_user_breakdown_legend.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Donut breakdown for one user (count in center).
class ProjectHomeUserBreakdownChart extends StatelessWidget {
  const ProjectHomeUserBreakdownChart({
    super.key,
    required this.userName,
    required this.items,
  });

  final String userName;
  final List<TaskStatusDataItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayName = userName.isEmpty ? '—' : userName;
    final chartItems = [
      for (final item in items)
        if (item.count > 0) item,
    ];
    final total = chartItems.fold<int>(0, (sum, item) => sum + item.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.taskBreakdownFor(displayName),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? scheme.onSurface : const Color(0xFF4A5568),
          ),
        ),
        const SizedBox(height: 16),
        if (chartItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                l10n.noResults,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          )
        else ...[
          SizedBox(
            height: 230,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 58,
                    sections: [
                      for (final item in chartItems)
                        PieChartSectionData(
                          value: item.count.toDouble(),
                          color:
                              projectHomeHexColor(item.statusBgColor) ??
                              AppColors.secondary,
                          radius: 48,
                          title: '${item.count}',
                          titleStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color:
                                projectHomeHexColor(item.statusFontColor) ??
                                Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    Text(
                      l10n.tasks,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ProjectHomeUserBreakdownLegend(items: chartItems),
        ],
      ],
    );
  }
}
