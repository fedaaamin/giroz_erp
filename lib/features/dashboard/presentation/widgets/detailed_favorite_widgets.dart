import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/campaign_performance.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/kpi_card_grid.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/revenue_win_ratio_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/sales_stages_chart.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/doughnut_chart.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/line_chart_painter.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_net_performance_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_performance_rankings.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_status_bar_chart.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_top_customers_section.dart';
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
      DashboardWidgetType.salesCards => _SalesCardsDetail(metrics: metrics),
      DashboardWidgetType.quotations => _StatDetailCard(
          type: type,
          title: l10n.quotations,
          value: '128',
          subtitle: '+12% vs last month',
          detail: 'Open: 42  ·  Accepted: 61  ·  Expired: 25',
          icon: Icons.request_quote_outlined,
          accent: AppColors.secondary,
          chartValues: const [42, 55, 48, 70, 62, 80, 74],
        ),
      DashboardWidgetType.salesOrders => _StatDetailCard(
          type: type,
          title: l10n.widgetSalesOrders,
          value: '86',
          subtitle: '+5% vs last month',
          detail: 'Processing: 18  ·  Fulfilled: 54  ·  Cancelled: 14',
          icon: Icons.shopping_bag_outlined,
          accent: const Color(0xFF2170E4),
          chartValues: const [30, 40, 35, 50, 48, 60, 58],
        ),
      DashboardWidgetType.deliveries => _StatDetailCard(
          type: type,
          title: l10n.deliveries,
          value: '64',
          subtitle: '92% on-time',
          detail: 'In transit: 12  ·  Delivered: 48  ·  Delayed: 4',
          icon: Icons.local_shipping_outlined,
          accent: AppColors.accentGreen,
          chartValues: const [20, 28, 26, 40, 38, 45, 44],
        ),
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
      DashboardWidgetType.targetedKpi => _SingleKpi(
          analytics: crmAnalytics,
          kpiId: 'targeted',
          fallback: const CrmKpiMetric(
            id: 'targeted',
            value: '29.02M',
            trendLabel: '+4.2%',
            trend: CrmTrendDirection.up,
          ),
        ),
      DashboardWidgetType.closedKpi => _SingleKpi(
          analytics: crmAnalytics,
          kpiId: 'closed',
          fallback: const CrmKpiMetric(
            id: 'closed',
            value: '14.95M',
            trendLabel: '+1.8%',
            trend: CrmTrendDirection.up,
          ),
        ),
      DashboardWidgetType.pipelineKpi => _SingleKpi(
          analytics: crmAnalytics,
          kpiId: 'pipeline',
          fallback: const CrmKpiMetric(
            id: 'pipeline',
            value: '17.57M',
            trendLabel: '-2.4%',
            trend: CrmTrendDirection.down,
          ),
        ),
      DashboardWidgetType.rateKpi => _SingleKpi(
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
                CrmSalesStage(id: 'closedWin', percent: 75, colorValue: 0xFFBA1A1A),
                CrmSalesStage(id: 'negotiation', percent: 62, colorValue: 0xFF0058BE),
                CrmSalesStage(id: 'lead', percent: 45, colorValue: 0xFF45464D),
                CrmSalesStage(id: 'qualify', percent: 12, colorValue: 0xFFC6C6CD),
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
      DashboardWidgetType.taskStatus => const _TaskStatusDetail(),
      DashboardWidgetType.priorityMatrix => const _PriorityMatrixDetail(),
      DashboardWidgetType.projectOverview => _StatDetailCard(
          type: type,
          title: l10n.widgetProjectOverview,
          value: '12',
          subtitle: '3 at risk',
          detail: 'Active: 7  ·  On hold: 2  ·  Done: 3',
          icon: Icons.folder_outlined,
          accent: AppColors.secondary,
          chartValues: const [4, 6, 5, 8, 7, 9, 8],
        ),
      DashboardWidgetType.attendanceGauge => _AttendanceDetail(metrics: metrics),
      DashboardWidgetType.payrollSummary => _StatDetailCard(
          type: type,
          title: l10n.widgetPayrollSummary,
          value: '\$84k',
          subtitle: l10n.payroll,
          detail: 'Paid: \$72k  ·  Pending: \$12k',
          icon: Icons.payments_outlined,
          accent: AppColors.accentGreen,
          chartValues: const [50, 55, 60, 58, 70, 68, 74],
        ),
      DashboardWidgetType.leaveRequests => _StatDetailCard(
          type: type,
          title: l10n.leaveRequests,
          value: '${metrics.leaveRequestsCount}',
          subtitle: 'open requests',
          detail:
              'Pending: ${metrics.leaveRequestsCount}  ·  Approved this month: 9',
          icon: Icons.event_busy_outlined,
          accent: const Color(0xFFBA1A1A),
          chartValues: [
            2,
            4,
            3,
            5,
            4,
            6,
            metrics.leaveRequestsCount.toDouble(),
          ],
        ),
    };
  }
}

class _SingleKpi extends StatelessWidget {
  const _SingleKpi({
    required this.kpiId,
    required this.fallback,
    this.analytics,
  });

  final CrmAnalytics? analytics;
  final String kpiId;
  final CrmKpiMetric fallback;

  @override
  Widget build(BuildContext context) {
    CrmKpiMetric metric = fallback;
    final list = analytics?.kpis;
    if (list != null) {
      for (final item in list) {
        if (item.id == kpiId) {
          metric = item;
          break;
        }
      }
    }
    return SizedBox(
      height: 148,
      child: CrmKpiCard(metric: metric),
    );
  }
}

class _DetailShell extends StatelessWidget {
  const _DetailShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SalesCardsDetail extends StatelessWidget {
  const _SalesCardsDetail({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return _DetailShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dashboardWidgetLabel(context, DashboardWidgetType.salesCards),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const WidgetFavoriteButton(type: DashboardWidgetType.salesCards),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$${(metrics.totalSales / 1000).toStringAsFixed(1)}k',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '+${metrics.salesGrowthPercent.toStringAsFixed(0)}% ${l10n.totalSales}',
            style: const TextStyle(
              color: AppColors.accentGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${l10n.firstWeek} → ${l10n.current}',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: LineChartPainter(
                values: metrics.salesTrend,
                lineColor: AppColors.secondary,
                fillColor: AppColors.secondary.withValues(alpha: 0.18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDetailCard extends StatelessWidget {
  const _StatDetailCard({
    required this.type,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.detail,
    required this.icon,
    required this.accent,
    required this.chartValues,
  });

  final DashboardWidgetType type;
  final String title;
  final String value;
  final String subtitle;
  final String detail;
  final IconData icon;
  final Color accent;
  final List<double> chartValues;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _DetailShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              WidgetFavoriteButton(type: type),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: LineChartPainter(
                values: chartValues,
                lineColor: accent,
                fillColor: accent.withValues(alpha: 0.16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceDetail extends StatelessWidget {
  const _AttendanceDetail({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final rate = metrics.attendancePresentRate;

    return _DetailShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.widgetAttendanceGauge,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.attendanceGauge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.attendanceOverview,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.presentRate,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(rate * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentGreen,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 8,
                        color: AppColors.accentGreen,
                        backgroundColor:
                            AppColors.accentGreen.withValues(alpha: 0.15),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${l10n.activeEmployees}: ${metrics.activeEmployees}',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              DoughnutChart(
                progress: rate,
                color: AppColors.accentGreen,
                child: const Icon(
                  Icons.fingerprint,
                  color: AppColors.accentGreen,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskStatusDetail extends StatelessWidget {
  const _TaskStatusDetail();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = const [
      ('Todo', 18, Color(0xFF5A6270)),
      ('In Progress', 24, AppColors.secondary),
      ('Review', 9, Color(0xFFE8A317)),
      ('Done', 41, AppColors.accentGreen),
    ];
    final total = items.fold<int>(0, (a, b) => a + b.$2);

    return _DetailShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dashboardWidgetLabel(context, DashboardWidgetType.taskStatus),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const WidgetFavoriteButton(type: DashboardWidgetType.taskStatus),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$total tasks',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.$1,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${item.$2}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: item.$2 / total,
                      minHeight: 8,
                      color: item.$3,
                      backgroundColor: item.$3.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PriorityMatrixDetail extends StatelessWidget {
  const _PriorityMatrixDetail();

  @override
  Widget build(BuildContext context) {
    final cells = const [
      ('Urgent', '8', Color(0xFFBA1A1A)),
      ('High', '14', Color(0xFFE8A317)),
      ('Medium', '22', AppColors.secondary),
      ('Low', '19', AppColors.accentGreen),
    ];

    return _DetailShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dashboardWidgetLabel(
                    context,
                    DashboardWidgetType.priorityMatrix,
                  ),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.priorityMatrix,
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: cells.map((cell) {
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cell.$3.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cell.$3.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      cell.$1,
                      style: TextStyle(
                        color: cell.$3,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cell.$2,
                      style: TextStyle(
                        color: cell.$3,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
