import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_section_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_profile_dashboard_attendance_pie.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_profile_dashboard_hours_bar_chart.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDashChartsSection extends StatelessWidget {
  const HrEmployeeDashChartsSection({
    super.key,
    required this.summary,
  });

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrDashboardSectionCard(
          title: l10n.hrWorkHours,
          isDark: isDark,
          scheme: scheme,
          child: HrProfileDashboardHoursBarChart(
            points: summary.barChartData,
          ),
        ),
        const SizedBox(height: 12),
        HrDashboardSectionCard(
          title: l10n.attendance,
          isDark: isDark,
          scheme: scheme,
          child: HrProfileDashboardAttendancePie(
            data: summary.pieChartData,
          ),
        ),
      ],
    );
  }
}
