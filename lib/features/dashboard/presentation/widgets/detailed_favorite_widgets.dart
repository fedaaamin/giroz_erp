import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/campaign_performance.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/revenue_win_ratio_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/sales_stages_chart.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/detailed_favorite_kpi_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/tasks/task_dashboard_cards.dart';
import 'package:giroz_erp/features/hr/presentation/pages/hr_dashboard_page.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_net_performance_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_performance_rankings.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_status_bar_chart.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_top_customers_section.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Full-detail favorite chart/widget for the Favorite Dashboard.
class DetailedFavoriteWidget extends StatelessWidget {
  const DetailedFavoriteWidget({
    super.key,
    required this.type,
    required this.metrics,
    this.crmAnalytics,
    this.salesDashboard = SalesDashboard.demo,
  });

  final DashboardWidgetType type;
  final DashboardMetrics metrics;
  final CrmAnalytics? crmAnalytics;
  final SalesDashboard salesDashboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return switch (type) {
      DashboardWidgetType.salesNetPerformance => SalesNetPerformanceCard(
          totalSales: salesDashboard.totalSales,
          returnsAmount: salesDashboard.returnsAmount,
          netRevenue: salesDashboard.netRevenue,
        ),
      DashboardWidgetType.salesQuotationsByStatus => SalesStatusBarChart(
          title: l10n.quotationsByStatus,
          bars: salesDashboard.quotationBars,
          favoriteType: DashboardWidgetType.salesQuotationsByStatus,
        ),
      DashboardWidgetType.salesOrdersByStatus => SalesStatusBarChart(
          title: l10n.salesOrdersByStatus,
          bars: salesDashboard.orderBars,
          favoriteType: DashboardWidgetType.salesOrdersByStatus,
        ),
      DashboardWidgetType.salesTopCustomers => SalesTopCustomersSection(
          customers: salesDashboard.topCustomers,
        ),
      DashboardWidgetType.salesPerformanceRankings => SalesPerformanceRankings(
          entries: salesDashboard.customerRankings,
          mode: SalesRankingMode.customers,
          expanded: false,
          onModeChanged: (_) {},
          onShowMore: () {},
        ),
      DashboardWidgetType.targetedKpi => DetailedFavoriteKpiCard(
          analytics: crmAnalytics,
          kpiId: 'targeted',
          fallback: const CrmKpiMetric(
            id: 'targeted',
            value: '29.02M',
            trendLabel: '+4.2%',
            trend: CrmTrendDirection.up,
          ),
        ),
      DashboardWidgetType.closedKpi => DetailedFavoriteKpiCard(
          analytics: crmAnalytics,
          kpiId: 'closed',
          fallback: const CrmKpiMetric(
            id: 'closed',
            value: '14.95M',
            trendLabel: '+1.8%',
            trend: CrmTrendDirection.up,
          ),
        ),
      DashboardWidgetType.pipelineKpi => DetailedFavoriteKpiCard(
          analytics: crmAnalytics,
          kpiId: 'pipeline',
          fallback: const CrmKpiMetric(
            id: 'pipeline',
            value: '17.57M',
            trendLabel: '-2.4%',
            trend: CrmTrendDirection.down,
          ),
        ),
      DashboardWidgetType.rateKpi => DetailedFavoriteKpiCard(
          analytics: crmAnalytics,
          kpiId: 'rate',
          fallback: const CrmKpiMetric(
            id: 'rate',
            value: '51.5%',
            trendLabel: 'stable',
            trend: CrmTrendDirection.stable,
          ),
        ),
      DashboardWidgetType.salesStagesRadial => SalesStagesChart(
          successRatePercent: crmAnalytics?.successRatePercent ?? 82,
          stages: crmAnalytics?.salesStages ??
              const [
                CrmSalesStage(
                  id: 'closedWin',
                  percent: 75,
                  colorValue: 0xFFBA1A1A,
                ),
                CrmSalesStage(
                  id: 'negotiation',
                  percent: 62,
                  colorValue: 0xFF0058BE,
                ),
                CrmSalesStage(id: 'lead', percent: 45, colorValue: 0xFF45464D),
                CrmSalesStage(
                  id: 'qualify',
                  percent: 12,
                  colorValue: 0xFFC6C6CD,
                ),
              ],
        ),
      DashboardWidgetType.campaignPerformance => CampaignPerformance(
          campaigns: crmAnalytics?.campaigns ??
              const [
                CrmCampaign(
                  id: 'instagram',
                  percent: 78,
                  startColor: 0xFFE1306C,
                  endColor: 0xFFF77737,
                  labelColor: 0xFFE1306C,
                ),
                CrmCampaign(
                  id: 'facebook',
                  percent: 62,
                  startColor: 0xFF1877F2,
                  endColor: 0xFF42A5F5,
                  labelColor: 0xFF1877F2,
                ),
                CrmCampaign(
                  id: 'outbound',
                  percent: 45,
                  startColor: 0xFF009668,
                  endColor: 0xFF34D399,
                  labelColor: 0xFF009668,
                ),
              ],
        ),
      DashboardWidgetType.revenueWinRatio => RevenueWinRatioCard(
          ratio: crmAnalytics?.revenueWinRatio ??
              CrmRevenueWinRatio(
                percent: metrics.revenueWinRatio * 100,
                dealsWon: '128',
                dealsLost: '34',
              ),
        ),
      DashboardWidgetType.projectOverview ||
      DashboardWidgetType.totalTasks ||
      DashboardWidgetType.taskStatus ||
      DashboardWidgetType.priorityMatrix =>
        TaskDashboardFavoriteCard(type: type),
      DashboardWidgetType.attendanceGauge ||
      DashboardWidgetType.payrollSummary ||
      DashboardWidgetType.totalEmployees ||
      DashboardWidgetType.payrollByDepartment ||
      DashboardWidgetType.employeeDistribution ||
      DashboardWidgetType.payslipAnalysis ||
      DashboardWidgetType.leaveRequests =>
        HrDashboardFavoriteCard(type: type),
    };
  }
}
