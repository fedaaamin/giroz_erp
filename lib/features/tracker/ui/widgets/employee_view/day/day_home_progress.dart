import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/day_home_progress_step.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Two-step Day Start progress: attendance → stock.
class DayHomeProgress extends StatelessWidget {
  const DayHomeProgress({
    super.key,
    required this.shiftLabel,
    required this.attendanceDone,
    required this.loadDone,
    required this.attendanceLabel,
    required this.loadLabel,
  });

  final String shiftLabel;
  final bool attendanceDone;
  final bool loadDone;
  final String attendanceLabel;
  final String loadLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return TrackerCard(
      soft: false,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.wb_sunny_outlined,
                size: 18,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shiftLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DayHomeProgressStep(
                  done: attendanceDone,
                  label: attendanceLabel,
                  step: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: isDark
                      ? scheme.onSurfaceVariant
                      : AppColors.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: DayHomeProgressStep(
                  done: loadDone,
                  label: loadLabel,
                  step: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
