import 'package:flutter/material.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_metric_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_section_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_charts.dart';


/// Same HR dashboard chart/metric cards used on Favorite Dashboard.
class HrDashboardFavoriteCard extends StatelessWidget {
  const HrDashboardFavoriteCard({super.key, required this.type});

  final DashboardWidgetType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return switch (type) {
      DashboardWidgetType.totalEmployees => HrMetricCard(
          icon: Icons.groups_outlined,
          title: hrDashboardText(context, 'TOTAL EMPLOYEES'),
          value: '1,284',
          badge: '+4%',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.totalEmployees,
        ),
      DashboardWidgetType.payrollSummary => HrMetricCard(
          icon: Icons.payments_outlined,
          title: hrDashboardText(context, 'TOTAL PAYROLL'),
          value: '\$4.2M',
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollSummary,
        ),
      DashboardWidgetType.payrollByDepartment => HrDashboardSectionCard(
          title: hrDashboardText(context, 'Payrolled by Department'),
          subtitle: hrDashboardText(context, 'Annualized Salary Breakdown'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollByDepartment,
          child: const HrPayrollBars(),
        ),
      DashboardWidgetType.attendanceGauge => HrDashboardSectionCard(
          title: hrDashboardText(context, 'Employees Attendance Per Department'),
          subtitle: hrDashboardText(context, 'Monthly Tracking Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.attendanceGauge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HrAttendanceLegend(scheme: scheme),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: HrAttendanceChart(scheme: scheme),
              ),
            ],
          ),
        ),
      DashboardWidgetType.employeeDistribution => HrFavoriteDistributionCard(
          isDark: isDark,
          scheme: scheme,
        ),
      DashboardWidgetType.leaveRequests => HrDashboardSectionCard(
          title: hrDashboardText(context, 'Leave Requests'),
          subtitle: hrDashboardText(context, 'Pending & recent leave activity'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.leaveRequests,
          child: const HrLeaveRequestsPreview(),
        ),
      DashboardWidgetType.payslipAnalysis => HrDashboardSectionCard(
          title: hrDashboardText(context, 'Employee PaySlips Analysis'),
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
    return HrDashboardSectionCard(
      title: hrDashboardText(context, 'Employee Distribution'),
      isDark: widget.isDark,
      scheme: widget.scheme,
      favoriteType: DashboardWidgetType.employeeDistribution,
      action: IconButton(
        tooltip: _showPie
            ? hrDashboardText(context, 'List view')
            : hrDashboardText(context, 'Pie chart'),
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

/// HR Connect dashboard body — app theme cards + interactive filters.
