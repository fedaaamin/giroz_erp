import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_segment_chip.dart';

class TaskDetailsSegmentTabs extends StatelessWidget {
  const TaskDetailsSegmentTabs({
    super.key,
    required this.commentsLabel,
    required this.activityLabel,
    required this.attachmentsLabel,
    required this.commentCount,
    required this.selectedIndex,
    required this.onChanged,
  });

  final String commentsLabel;
  final String activityLabel;
  final String attachmentsLabel;
  final int commentCount;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: TaskDetailsSegmentChip(
              label: commentsLabel,
              badge: '$commentCount',
              selected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),
          Expanded(
            child: TaskDetailsSegmentChip(
              label: activityLabel,
              selected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
          Expanded(
            child: TaskDetailsSegmentChip(
              label: attachmentsLabel,
              selected: selectedIndex == 2,
              onTap: () => onChanged(2),
            ),
          ),
        ],
      ),
    );
  }
}
