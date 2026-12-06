import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hex_color.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_status_chart_legend.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeStatusChart extends StatelessWidget {
  const ProjectHomeStatusChart({super.key, required this.items});

  final List<TaskStatusDataItem> items;

  int get _total {
    var total = 0;
    for (final item in items) {
      total += item.count;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = _total;
    final chartItems = [
      for (final item in items)
        if (item.count > 0) item,
    ];

    if (chartItems.isEmpty || total <= 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            l10n.noResults,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 52,
                  sections: [
                    for (final item in chartItems)
                      PieChartSectionData(
                        value: item.count.toDouble(),
                        color:
                            projectHomeHexColor(item.statusBgColor) ??
                            AppColors.secondary,
                        radius: 48,
                        title: item.count > 0 ? '${item.count}' : '',
                        titleStyle: TextStyle(
                          fontSize: 11,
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
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                  Text(
                    l10n.tasks,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ProjectHomeStatusChartLegend(items: chartItems),
      ],
    );
  }
}
