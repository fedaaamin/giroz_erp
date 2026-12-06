import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hex_color.dart';

class ProjectHomeStatusChartLegend extends StatelessWidget {
  const ProjectHomeStatusChartLegend({super.key, required this.items});

  final List<TaskStatusDataItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      projectHomeHexColor(item.statusBgColor) ??
                      AppColors.secondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${item.statusName.isEmpty ? '—' : item.statusName} (${item.count})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
