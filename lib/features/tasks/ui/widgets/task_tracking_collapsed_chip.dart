import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class TaskTrackingCollapsedChip extends StatelessWidget {
  const TaskTrackingCollapsedChip({
    super.key,
    required this.elapsed,
  });

  final String elapsed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      elevation: 3,
      shadowColor: AppColors.secondary.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 7, 11, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.drag_indicator_rounded,
              size: 14,
              color: Colors.white70,
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.play_circle_filled_rounded,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              elapsed,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
                fontFeatures: [FontFeature.tabularFigures()],
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
