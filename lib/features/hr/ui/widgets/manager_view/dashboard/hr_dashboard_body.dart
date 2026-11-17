import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_tracking_section.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_metric_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_section_card.dart';

import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_distribution_charts.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_leave_requests_preview.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payroll_bars.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_charts.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_section_loading_wrap.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDashboardBody extends StatelessWidget {
  const HrDashboardBody({
    super.key,
    required this.overview,
    required this.isLoading,
    required this.hasError,
    this.errorMessage,
    this.isUpdatingPayroll = false,
    this.isUpdatingAttendance = false,
    this.isUpdatingPayslip = false,
    required this.showPieDistribution,
    required this.selectedEmployee,
    required this.onToggleDistribution,
    required this.onOpenDateRangeFilter,
    required this.onOpenAttendanceFilter,
    required this.onOpenPayslipFilter,
    required this.onRetry,
    required this.onRefresh,
  });

  final HrDashboardOverview overview;
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;
  final bool isUpdatingPayroll;
  final bool isUpdatingAttendance;
  final bool isUpdatingPayslip;
  final bool showPieDistribution;
  final String selectedEmployee;
  final VoidCallback onToggleDistribution;
  final VoidCallback onOpenDateRangeFilter;
  final VoidCallback onOpenAttendanceFilter;
  final VoidCallback onOpenPayslipFilter;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    if (isLoading && overview.metrics.totalEmployees == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError && overview.metrics.totalEmployees == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage ?? l10n.errorGeneric,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRetry,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    final metrics = overview.metrics;
    final employeeLabel = selectedEmployee.trim().isEmpty
        ? (overview.payslipsAnalysis.employeeName.isEmpty
            ? l10n.employee
            : overview.payslipsAnalysis.employeeName)
        : selectedEmployee;

    return AppPullRefresh(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: HrMetricCard(
                  icon: Icons.groups_outlined,
                  title: l10n.hrDashboardTotalEmployees,
                  value: '${metrics.totalEmployees}',
                  badge: metrics.growthRateFormatted.isEmpty
                      ? null
                      : metrics.growthRateFormatted,
                  isDark: isDark,
                  scheme: scheme,
                  favoriteType: DashboardWidgetType.totalEmployees,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: HrMetricCard(
                  icon: Icons.payments_outlined,
                  title: l10n.hrDashboardTotalPayroll,
                  value: metrics.totalPayrollFormatted.isEmpty
                      ? '${metrics.currencySymbol}${metrics.totalPayroll}'
                      : metrics.totalPayrollFormatted,
                  isDark: isDark,
                  scheme: scheme,
                  favoriteType: DashboardWidgetType.payrollSummary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          HrDashboardSectionCard(
            title: l10n.hrDashboardPayrolledByDept,
            subtitle: l10n.hrDashboardAnnualizedSalary,
            isDark: isDark,
            scheme: scheme,
            favoriteType: DashboardWidgetType.payrollByDepartment,
            action: IconButton(
              tooltip: l10n.filterOptions,
              onPressed: onOpenDateRangeFilter,
              icon: Icon(Icons.tune_rounded, color: scheme.onSurfaceVariant),
            ),
            child: HrSectionLoadingWrap(
              isLoading: isUpdatingPayroll,
              child: HrPayrollBars(items: overview.departmentPayrolls.items),
            ),
          ),
          const SizedBox(height: 16),
          HrDashboardSectionCard(
            title:
                l10n.hrDashboardAttendancePerDept,
            subtitle: l10n.hrDashboardMonthlyTracking,
            isDark: isDark,
            scheme: scheme,
            favoriteType: DashboardWidgetType.attendanceGauge,
            action: IconButton(
              tooltip: l10n.filter,
              onPressed: onOpenAttendanceFilter,
              icon: Icon(
                Icons.filter_list_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: HrSectionLoadingWrap(
              isLoading: isUpdatingAttendance,
              child: HrAttendanceTrackingSection(
                points: overview.attendanceTracking.dataPoints,
              ),
            ),
          ),
          const SizedBox(height: 16),
          HrDashboardSectionCard(
            title: l10n.widgetEmployeeDistribution,
            isDark: isDark,
            scheme: scheme,
            favoriteType: DashboardWidgetType.employeeDistribution,
            action: IconButton(
              tooltip: showPieDistribution
                  ? l10n.hrDashboardListView
                  : l10n.hrDashboardPieChart,
              onPressed: onToggleDistribution,
              icon: Icon(
                showPieDistribution
                    ? Icons.list_alt_rounded
                    : Icons.pie_chart_outline_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: showPieDistribution
                  ? HrDistributionPie(
                      key: const ValueKey('pie'),
                      scheme: scheme,
                      items: overview.employeeDistribution,
                      totalEmployees: metrics.totalEmployees,
                    )
                  : HrDistributionList(
                      key: const ValueKey('list'),
                      scheme: scheme,
                      items: overview.employeeDistribution,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          HrDashboardSectionCard(
            title: l10n.hrDashboardLeaveRequests,
            subtitle: l10n.hrDashboardLeavePendingRecent,
            isDark: isDark,
            scheme: scheme,
            favoriteType: DashboardWidgetType.leaveRequests,
            child: HrLeaveRequestsPreview(
              items: overview.recentLeaveRequests,
            ),
          ),
          const SizedBox(height: 16),
          HrDashboardSectionCard(
            title: l10n.hrDashboardPayslipsAnalysis,
            isDark: isDark,
            scheme: scheme,
            favoriteType: DashboardWidgetType.payslipAnalysis,
            action: IconButton(
              tooltip: l10n.filter,
              onPressed: onOpenPayslipFilter,
              icon: Icon(
                Icons.filter_list_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: HrSectionLoadingWrap(
              isLoading: isUpdatingPayslip,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: onOpenPayslipFilter,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                employeeLabel.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: HrPayslipBars(
                      scheme: scheme,
                      monthlyData: overview.payslipsAnalysis.monthlyData,
                    ),
                  ),
                  const SizedBox(height: 12),
                  HrPayslipLegend(scheme: scheme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
