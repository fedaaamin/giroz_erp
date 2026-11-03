import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_profile_dashboard_attendance_pie.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_profile_dashboard_hours_bar_chart.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/my_profile_dashboard_chart_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyProfileDashboardChartsBlock extends StatelessWidget {
  const MyProfileDashboardChartsBlock({
    super.key,
    required this.summary,
  });

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        MyProfileDashboardChartCard(
          title: l10n.hrWorkHours,
          child: HrProfileDashboardHoursBarChart(
            points: summary.barChartData,
          ),
        ),
        const SizedBox(height: 12),
        MyProfileDashboardChartCard(
          title: l10n.attendance,
          child: HrProfileDashboardAttendancePie(
            data: summary.pieChartData,
          ),
        ),
      ],
    );
  }
}
