import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/my_profile_dashboard_hours_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyProfileDashboardHoursProgressCard extends StatelessWidget {
  const MyProfileDashboardHoursProgressCard({super.key, required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.hrWorkHours,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          MyProfileDashboardHoursRow(
            label: l10n.today,
            actual: summary.todayWorkingHours,
            requiredHours: summary.requiredDayWorkingHours,
            accent: AppColors.accentGreen,
          ),
          const SizedBox(height: 14),
          MyProfileDashboardHoursRow(
            label: '${l10n.hrWorkHours} · 7d',
            actual: summary.workingHoursCurrentWeek,
            requiredHours: summary.requiredWeekWorkingHours,
            accent: AppColors.secondary,
          ),
          const SizedBox(height: 14),
          MyProfileDashboardHoursRow(
            label: '${l10n.hrWorkHours} · 30d',
            actual: summary.workingHoursCurrentMonth,
            requiredHours: summary.requiredMonthWorkingHours,
            accent: AppColors.secondaryBright,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(
                alpha: isDark ? 0.18 : 0.08,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.timelapse_rounded,
                  size: 18,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l10n.hrWorkHours} · avg',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  '${_fmt(summary.averageWorkingHoursPerMonth)}h',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double value) {
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }
}
