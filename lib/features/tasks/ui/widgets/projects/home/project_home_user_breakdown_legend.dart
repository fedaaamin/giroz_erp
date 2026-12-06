import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hex_color.dart';

/// Square swatch legend (screenshot-style).
class ProjectHomeUserBreakdownLegend extends StatelessWidget {
  const ProjectHomeUserBreakdownLegend({super.key, required this.items});

  final List<TaskStatusDataItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      spacing: 16,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color:
                      projectHomeHexColor(item.statusBgColor) ??
                      AppColors.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                item.statusName.isEmpty ? '—' : item.statusName,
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
