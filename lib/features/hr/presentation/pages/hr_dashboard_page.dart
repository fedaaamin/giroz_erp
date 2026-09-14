import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_charts.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_metric_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_section_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheets.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_favorite_card.dart';
export 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheets.dart' show showHrSearchFilterModal;


/// HR Connect dashboard body — app theme cards + interactive filters.
class HrDashboardPage extends StatefulWidget {
  const HrDashboardPage({super.key});

  @override
  State<HrDashboardPage> createState() => _HrDashboardPageState();
}


class _HrDashboardPageState extends State<HrDashboardPage> {
  bool _showPieDistribution = false;
  String _selectedEmployee = 'Elena Rodriguez';
  String _dateRange = 'Last 30 Days';

  Future<void> _openDateRangeFilter() async {
    final l10n = AppLocalizations.of(context);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => HrFilterSheet(
        title: l10n.filterOptions,
        label: l10n.dateRangeType,
        value: _dateRange,
        options: [
          hrDashboardText(context, 'Last 30 Days'),
          hrDashboardText(context, 'Last Quarter'),
          hrDashboardText(context, 'Year to Date'),
        ],
        applyLabel: l10n.apply,
        cancelLabel: l10n.close,
      ),
    );
    if (result != null && mounted) setState(() => _dateRange = result);
  }

  Future<void> _openPayslipFilter() async {
    final result = await showModalBottomSheet<HrPayslipFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) => const HrPayslipFilterSheet(),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.employee != null && result.employee!.trim().isNotEmpty) {
        _selectedEmployee = result.employee!.trim();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: HrMetricCard(
                icon: Icons.groups_outlined,
                title: hrDashboardText(context, 'TOTAL EMPLOYEES'),
                value: '1,284',
                badge: '+4%',
                isDark: isDark,
                scheme: scheme,
                favoriteType: DashboardWidgetType.totalEmployees,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HrMetricCard(
                icon: Icons.payments_outlined,
                title: hrDashboardText(context, 'TOTAL PAYROLL'),
                value: '\$4.2M',
                isDark: isDark,
                scheme: scheme,
                favoriteType: DashboardWidgetType.payrollSummary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        HrDashboardSectionCard(
          title: hrDashboardText(context, 'Payrolled by Department'),
          subtitle: hrDashboardText(context, 'Annualized Salary Breakdown'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payrollByDepartment,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filterOptions,
            onPressed: _openDateRangeFilter,
            icon: Icon(Icons.tune_rounded, color: scheme.onSurfaceVariant),
          ),
          child: const HrPayrollBars(),
        ),
        const SizedBox(height: 16),
        HrDashboardSectionCard(
          title: hrDashboardText(context, 'Employees Attendance Per Department'),
          subtitle: hrDashboardText(context, 'Monthly Tracking Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.attendanceGauge,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filter,
            onPressed: _openPayslipFilter,
            icon: Icon(Icons.filter_list_rounded, color: scheme.onSurfaceVariant),
          ),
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
        const SizedBox(height: 16),
        HrDashboardSectionCard(
          title: hrDashboardText(context, 'Employee Distribution'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.employeeDistribution,
          action: IconButton(
            tooltip: _showPieDistribution
                ? hrDashboardText(context, 'List view')
                : hrDashboardText(context, 'Pie chart'),
            onPressed: () =>
                setState(() => _showPieDistribution = !_showPieDistribution),
            icon: Icon(
              _showPieDistribution
                  ? Icons.list_alt_rounded
                  : Icons.pie_chart_outline_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: _showPieDistribution
                ? HrDistributionPie(key: const ValueKey('pie'), scheme: scheme)
                : HrDistributionList(
                    key: const ValueKey('list'),
                    scheme: scheme,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        HrDashboardSectionCard(
          title: hrDashboardText(context, 'Leave Requests'),
          subtitle: hrDashboardText(context, 'Pending & recent leave activity'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.leaveRequests,
          child: const HrLeaveRequestsPreview(),
        ),
        const SizedBox(height: 16),
        HrDashboardSectionCard(
          title: hrDashboardText(context, 'Employee PaySlips Analysis'),
          isDark: isDark,
          scheme: scheme,
          favoriteType: DashboardWidgetType.payslipAnalysis,
          action: IconButton(
            tooltip: AppLocalizations.of(context).filter,
            onPressed: _openPayslipFilter,
            icon: Icon(Icons.filter_list_rounded, color: scheme.onSurfaceVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: _openPayslipFilter,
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
                            _selectedEmployee.toUpperCase(),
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
                child: HrPayslipBars(scheme: scheme),
              ),
              const SizedBox(height: 12),
              HrPayslipLegend(scheme: scheme),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Sheets ─────────────────────────────────────────────────────────────────
