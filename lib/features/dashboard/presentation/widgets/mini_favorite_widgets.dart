import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_attendance_gauge_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_campaign_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_kpi_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_sales_stages_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_stat_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_win_ratio_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_cards.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MiniFavoriteWidgetCard extends StatelessWidget {
  const MiniFavoriteWidgetCard({
    super.key,
    required this.type,
    required this.metrics,
    this.crmAnalytics,
  });

  final DashboardWidgetType type;
  final DashboardMetrics metrics;
  final CrmAnalytics? crmAnalytics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Stack(
      children: [
        Positioned.fill(child: _body(context, l10n)),
        PositionedDirectional(
          top: 4,
          end: 4,
          child: WidgetFavoriteButton(type: type, size: 18),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    return switch (type) {
      DashboardWidgetType.salesNetPerformance => MiniStatCard(
          title: l10n.netPerformanceOverview,
          value: '3.14M',
          subtitle: l10n.netRevenue,
          icon: Icons.payments_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.salesQuotationsByStatus => MiniStatCard(
          title: l10n.quotationsByStatus,
          value: '3',
          subtitle: l10n.quotes,
          icon: Icons.bar_chart_rounded,
          accent: const Color(0xFF004AC6),
        ),
      DashboardWidgetType.salesOrdersByStatus => MiniStatCard(
          title: l10n.salesOrdersByStatus,
          value: '5',
          subtitle: l10n.orders,
          icon: Icons.stacked_bar_chart_rounded,
          accent: const Color(0xFFFF8A80),
        ),
      DashboardWidgetType.salesTopCustomers => MiniStatCard(
          title: l10n.topCustomers,
          value: '\$1.2M',
          subtitle: 'Global Solutions'.mock(context),
          icon: Icons.business_rounded,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.salesPerformanceRankings => MiniStatCard(
          title: l10n.performanceRankings,
          value: '1.27M',
          subtitle: 'ahmed c'.mock(context),
          icon: Icons.emoji_events_outlined,
          accent: const Color(0xFFFFC107),
        ),
      DashboardWidgetType.targetedKpi => MiniKpiCard(
          analytics: crmAnalytics,
          kpiId: 'targeted',
          type: DashboardWidgetType.targetedKpi,
          fallbackValue: '29.02M',
          fallbackTrend: '+4.2%',
          accent: const Color(0xFF2170E4),
          icon: Icons.track_changes,
        ),
      DashboardWidgetType.closedKpi => MiniKpiCard(
          analytics: crmAnalytics,
          kpiId: 'closed',
          type: DashboardWidgetType.closedKpi,
          fallbackValue: '14.95M',
          fallbackTrend: '+1.8%',
          accent: AppColors.accentGreen,
          icon: Icons.check_circle,
        ),
      DashboardWidgetType.pipelineKpi => MiniKpiCard(
          analytics: crmAnalytics,
          kpiId: 'pipeline',
          type: DashboardWidgetType.pipelineKpi,
          fallbackValue: '17.57M',
          fallbackTrend: '-2.4%',
          accent: AppColors.secondary,
          icon: Icons.storage,
        ),
      DashboardWidgetType.rateKpi => MiniKpiCard(
          analytics: crmAnalytics,
          kpiId: 'rate',
          type: DashboardWidgetType.rateKpi,
          fallbackValue: '51.5%',
          fallbackTrend: 'stable',
          accent: const Color(0xFFBA1A1A),
          icon: Icons.analytics,
        ),
      DashboardWidgetType.salesStagesRadial => MiniSalesStagesCard(
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.campaignPerformance => MiniCampaignCard(
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.revenueWinRatio => MiniWinRatioCard(
          metrics: metrics,
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.projectOverview ||
      DashboardWidgetType.totalTasks ||
      DashboardWidgetType.taskStatus ||
      DashboardWidgetType.priorityMatrix =>
        TaskDashboardFavoriteCard(type: type),
      DashboardWidgetType.attendanceGauge => MiniAttendanceGaugeCard(
          metrics: metrics,
        ),
      DashboardWidgetType.payrollSummary => MiniStatCard(
          title: l10n.widgetPayrollSummary,
          value: '\$4.2M',
          subtitle: l10n.payroll,
          icon: Icons.payments_outlined,
          accent: AppColors.accentGreen,
        ),
      DashboardWidgetType.totalEmployees => MiniStatCard(
          title: l10n.widgetTotalEmployees,
          value: '1,284',
          subtitle: l10n.activeEmployees,
          icon: Icons.groups_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.payrollByDepartment => MiniStatCard(
          title: l10n.widgetPayrollByDepartment,
          value: '\$4.2M',
          subtitle: l10n.payroll,
          icon: Icons.account_balance_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.employeeDistribution => MiniStatCard(
          title: l10n.widgetEmployeeDistribution,
          value: '1,284',
          subtitle: l10n.activeEmployees,
          icon: Icons.pie_chart_outline_rounded,
          accent: AppColors.secondaryBright,
        ),
      DashboardWidgetType.payslipAnalysis => MiniStatCard(
          title: l10n.widgetPayslipAnalysis,
          value: '\$8.4k',
          subtitle: l10n.payroll,
          icon: Icons.receipt_long_outlined,
          accent: AppColors.accentAmber,
        ),
      DashboardWidgetType.leaveRequests => MiniStatCard(
          title: l10n.leaveRequests,
          value: '${metrics.leaveRequestsCount}',
          subtitle: l10n.open,
          icon: Icons.event_busy_outlined,
          accent: const Color(0xFFBA1A1A),
        ),
    };
  }
}
