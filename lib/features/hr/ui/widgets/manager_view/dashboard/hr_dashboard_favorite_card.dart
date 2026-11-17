import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_tracking_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_metric_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_section_card.dart';

import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_distribution_charts.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_leave_requests_preview.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payroll_bars.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_charts.dart';


/// Same HR dashboard chart/metric cards used on Favorite Dashboard.
class HrDashboardFavoriteCard extends StatelessWidget {
  const HrDashboardFavoriteCard({super.key, required this.type});

  final DashboardWidgetType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return switch (type) {
      DashboardWidgetType.totalEmployees => HrMetricCard(
          icon: Icons.groups_outlined,
          title: l10n.hrDashboardTotalEmployees,
          value: '1,284',
          badge: '+4%',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.totalEmployees,
        ),
      DashboardWidgetType.payrollSummary => HrMetricCard(
          icon: Icons.payments_outlined,
          title: l10n.hrDashboardTotalPayroll,
          value: '\$4.2M',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollSummary,
        ),
      DashboardWidgetType.payrollByDepartment => HrDashboardSectionCard(
          title: l10n.hrDashboardPayrolledByDept,
          subtitle: l10n.hrDashboardAnnualizedSalary,
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollByDepartment,
          child: const HrPayrollBars(),
        ),
      DashboardWidgetType.attendanceGauge => HrDashboardSectionCard(
          title: l10n.hrDashboardAttendancePerDept,
          subtitle: l10n.hrDashboardMonthlyTracking,
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.attendanceGauge,
          child: const HrAttendanceTrackingSection(),
        ),
      DashboardWidgetType.employeeDistribution => HrFavoriteDistributionCard(
          isDark: isDark,
          scheme: scheme,
        ),
      DashboardWidgetType.leaveRequests => HrDashboardSectionCard(
          title: l10n.hrDashboardLeaveRequests,
          subtitle: l10n.hrDashboardLeavePendingRecent,
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.leaveRequests,
          child: const HrLeaveRequestsPreview(),
        ),
      DashboardWidgetType.payslipAnalysis => HrDashboardSectionCard(
          title: l10n.hrDashboardPayslipsAnalysis,
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payslipAnalysis,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                child: HrPayslipBars(scheme: scheme),
              ),
              const SizedBox(height: 12),
              HrPayslipLegend(scheme: scheme),
            ],
          ),
        ),
      _ => const SizedBox.shrink(),
    };
  }
}


class HrFavoriteDistributionCard extends StatefulWidget {
  const HrFavoriteDistributionCard({super.key, 
    required this.isDark,
    required this.scheme,
  });

  final bool isDark;
  final ColorScheme scheme;

  @override
  State<HrFavoriteDistributionCard> createState() =>
      _HrFavoriteDistributionCardState();
}


class _HrFavoriteDistributionCardState extends State<HrFavoriteDistributionCard> {
  bool _showPie = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HrDashboardSectionCard(
      title: l10n.widgetEmployeeDistribution,
      isDark: widget.isDark,
      scheme: widget.scheme,
      favoriteType: DashboardWidgetType.employeeDistribution,
      action: IconButton(
        tooltip: _showPie
            ? l10n.hrDashboardListView
            : l10n.hrDashboardPieChart,
        onPressed: () => setState(() => _showPie = !_showPie),
        icon: Icon(
          _showPie
              ? Icons.list_alt_rounded
              : Icons.pie_chart_outline_rounded,
          color: widget.scheme.onSurfaceVariant,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _showPie
            ? HrDistributionPie(
                key: const ValueKey('pie'),
                scheme: widget.scheme,
              )
            : HrDistributionList(
                key: const ValueKey('list'),
                scheme: widget.scheme,
              ),
      ),
    );
  }
}
