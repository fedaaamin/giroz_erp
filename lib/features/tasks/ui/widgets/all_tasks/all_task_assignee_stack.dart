import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/mini_avatar.dart';

/// Overlapping assignee avatars; shows overflow count when more than [maxVisible].
class AllTaskAssigneeStack extends StatelessWidget {
  const AllTaskAssigneeStack({
    super.key,
    required this.assignees,
    this.maxVisible = 3,
  });

  final List<String> assignees;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    if (assignees.isEmpty) return const SizedBox.shrink();

    final visibleCount =
        assignees.length > maxVisible ? maxVisible : assignees.length;
    final overflow = assignees.length - visibleCount;
    final width =
        28.0 + ((visibleCount - 1) * 16.0) + (overflow > 0 ? 20.0 : 0.0);

    return SizedBox(
      width: width,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visibleCount; i++)
            Positioned(
              left: i * 16.0,
              child: MiniAvatar(assignees[i]),
            ),
          if (overflow > 0)
            Positioned(
              left: visibleCount * 16.0,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  '+$overflow',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
