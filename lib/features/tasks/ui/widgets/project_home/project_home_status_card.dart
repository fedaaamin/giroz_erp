import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_hex_color.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_status_tile_badge.dart';

class ProjectHomeStatusCard extends StatelessWidget {
  const ProjectHomeStatusCard({
    super.key,
    required this.item,
    required this.totalCount,
  });

  final TaskStatusDataItem item;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        projectHomeHexColor(item.statusBgColor) ?? AppColors.secondary;
    final ratio = totalCount <= 0
        ? 0.0
        : (item.count / totalCount).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.28 : 0.12),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.statusName.isEmpty ? '—' : item.statusName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                ),
                ProjectHomeStatusTileBadge(
                  label: '${(ratio * 100).round()}% · ${item.count}',
                  accent: accent,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                color: accent,
                backgroundColor: accent.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
