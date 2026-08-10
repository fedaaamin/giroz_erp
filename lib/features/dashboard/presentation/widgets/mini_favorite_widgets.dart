import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/doughnut_chart.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/line_chart_painter.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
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
      DashboardWidgetType.salesCards => _SalesCardsMini(metrics: metrics),
      DashboardWidgetType.quotations => _StatMini(
          title: l10n.quotations,
          value: '128',
          subtitle: '+12%',
          icon: Icons.request_quote_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.salesOrders => _StatMini(
          title: l10n.widgetSalesOrders,
          value: '86',
          subtitle: '+5%',
          icon: Icons.shopping_bag_outlined,
          accent: const Color(0xFF2170E4),
        ),
      DashboardWidgetType.deliveries => _StatMini(
          title: l10n.deliveries,
          value: '64',
          subtitle: '92%',
          icon: Icons.local_shipping_outlined,
          accent: AppColors.accentGreen,
        ),
      DashboardWidgetType.salesNetPerformance => _StatMini(
          title: l10n.netPerformanceOverview,
          value: '3.14M',
          subtitle: l10n.netRevenue,
          icon: Icons.payments_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.salesQuotationsByStatus => _StatMini(
          title: l10n.quotationsByStatus,
          value: '3',
          subtitle: l10n.quotes,
          icon: Icons.bar_chart_rounded,
          accent: const Color(0xFF004AC6),
        ),
      DashboardWidgetType.salesOrdersByStatus => _StatMini(
          title: l10n.salesOrdersByStatus,
          value: '5',
          subtitle: l10n.orders,
          icon: Icons.stacked_bar_chart_rounded,
          accent: const Color(0xFFFF8A80),
        ),
      DashboardWidgetType.salesTopCustomers => _StatMini(
          title: l10n.topCustomers,
          value: '\$1.2M',
          subtitle: 'Global Solutions',
          icon: Icons.business_rounded,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.salesPerformanceRankings => _StatMini(
          title: l10n.performanceRankings,
          value: '1.27M',
          subtitle: 'ahmed c',
          icon: Icons.emoji_events_outlined,
          accent: const Color(0xFFFFC107),
        ),
      DashboardWidgetType.targetedKpi => _KpiMini(
          analytics: crmAnalytics,
          kpiId: 'targeted',
          type: DashboardWidgetType.targetedKpi,
          fallbackValue: '29.02M',
          fallbackTrend: '+4.2%',
          accent: const Color(0xFF2170E4),
          icon: Icons.track_changes,
        ),
      DashboardWidgetType.closedKpi => _KpiMini(
          analytics: crmAnalytics,
          kpiId: 'closed',
          type: DashboardWidgetType.closedKpi,
          fallbackValue: '14.95M',
          fallbackTrend: '+1.8%',
          accent: AppColors.accentGreen,
          icon: Icons.check_circle,
        ),
      DashboardWidgetType.pipelineKpi => _KpiMini(
          analytics: crmAnalytics,
          kpiId: 'pipeline',
          type: DashboardWidgetType.pipelineKpi,
          fallbackValue: '17.57M',
          fallbackTrend: '-2.4%',
          accent: AppColors.secondary,
          icon: Icons.storage,
        ),
      DashboardWidgetType.rateKpi => _KpiMini(
          analytics: crmAnalytics,
          kpiId: 'rate',
          type: DashboardWidgetType.rateKpi,
          fallbackValue: '51.5%',
          fallbackTrend: 'stable',
          accent: const Color(0xFFBA1A1A),
          icon: Icons.analytics,
        ),
      DashboardWidgetType.salesStagesRadial => _SalesStagesMini(
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.campaignPerformance => _CampaignMini(
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.revenueWinRatio => _WinRatioMini(
          metrics: metrics,
          analytics: crmAnalytics,
        ),
      DashboardWidgetType.taskStatus => _TaskStatusMini(),
      DashboardWidgetType.priorityMatrix => _PriorityMini(),
      DashboardWidgetType.projectOverview => _StatMini(
          title: l10n.widgetProjectOverview,
          value: '12',
          subtitle: '3 at risk',
          icon: Icons.folder_outlined,
          accent: AppColors.secondary,
        ),
      DashboardWidgetType.attendanceGauge => _AttendanceGaugeMini(
          metrics: metrics,
        ),
      DashboardWidgetType.payrollSummary => _StatMini(
          title: l10n.widgetPayrollSummary,
          value: '\$84k',
          subtitle: l10n.payroll,
          icon: Icons.payments_outlined,
          accent: AppColors.accentGreen,
        ),
      DashboardWidgetType.leaveRequests => _StatMini(
          title: l10n.leaveRequests,
          value: '${metrics.leaveRequestsCount}',
          subtitle: 'open',
          icon: Icons.event_busy_outlined,
          accent: const Color(0xFFBA1A1A),
        ),
    };
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SalesCardsMini extends StatelessWidget {
  const _SalesCardsMini({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(context, DashboardWidgetType.salesCards),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '\$${(metrics.totalSales / 1000).toStringAsFixed(1)}k',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(
            '+${metrics.salesGrowthPercent.toStringAsFixed(0)}% ${l10n.totalSales}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.accentGreen,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CustomPaint(
              painter: LineChartPainter(
                values: metrics.salesTrend,
                lineColor: AppColors.secondary,
                fillColor: AppColors.secondary.withValues(alpha: 0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(icon, size: 16, color: accent),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiMini extends StatelessWidget {
  const _KpiMini({
    required this.kpiId,
    required this.type,
    required this.fallbackValue,
    required this.fallbackTrend,
    required this.accent,
    required this.icon,
    this.analytics,
  });

  final CrmAnalytics? analytics;
  final String kpiId;
  final DashboardWidgetType type;
  final String fallbackValue;
  final String fallbackTrend;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    CrmKpiMetric? kpi;
    final list = analytics?.kpis;
    if (list != null) {
      for (final item in list) {
        if (item.id == kpiId) {
          kpi = item;
          break;
        }
      }
    }
    return _StatMini(
      title: dashboardWidgetLabel(context, type),
      value: kpi?.value ?? fallbackValue,
      subtitle: kpi?.trendLabel ?? fallbackTrend,
      icon: icon,
      accent: accent,
    );
  }
}

class _SalesStagesMini extends StatelessWidget {
  const _SalesStagesMini({this.analytics});

  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rate = analytics?.successRatePercent ?? 82;
    final stages = analytics?.salesStages.take(3).toList() ??
        const [
          CrmSalesStage(id: 'a', percent: 75, colorValue: 0xFFBA1A1A),
          CrmSalesStage(id: 'b', percent: 62, colorValue: 0xFF0058BE),
          CrmSalesStage(id: 'c', percent: 45, colorValue: 0xFF45464D),
        ];

    return _CardShell(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              dashboardWidgetLabel(
                context,
                DashboardWidgetType.salesStagesRadial,
              ),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(88),
                  painter: _MiniRingsPainter(stages: stages),
                ),
                Text(
                  '${rate.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRingsPainter extends CustomPainter {
  _MiniRingsPainter({required this.stages});

  final List<CrmSalesStage> stages;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radii = <double>[0.42, 0.32, 0.22];
    for (var i = 0; i < radii.length && i < stages.length; i++) {
      final radius = size.width * radii[i];
      final track = Paint()
        ..color = Colors.black.withValues(alpha: 0.05)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5;
      canvas.drawCircle(center, radius, track);
      final progress = Paint()
        ..color = Color(stages[i].colorValue)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * (stages[i].percent / 100).clamp(0.0, 1.0),
        false,
        progress,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniRingsPainter oldDelegate) =>
      oldDelegate.stages != stages;
}

class _CampaignMini extends StatelessWidget {
  const _CampaignMini({this.analytics});

  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final campaigns = analytics?.campaigns ??
        const [
          CrmCampaign(
            id: 'instagram',
            percent: 78,
            startColor: 0xFFF06292,
            endColor: 0xFFD81B60,
            labelColor: 0xFF2170E4,
          ),
          CrmCampaign(
            id: 'facebook',
            percent: 62,
            startColor: 0xFF42A5F5,
            endColor: 0xFF0058BE,
            labelColor: 0xFF0058BE,
          ),
        ];

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(
              context,
              DashboardWidgetType.campaignPerformance,
            ),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...campaigns.take(2).map((c) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.id,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${c.percent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(c.labelColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: c.percent / 100,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: Color(c.endColor),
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

class _WinRatioMini extends StatelessWidget {
  const _WinRatioMini({required this.metrics, this.analytics});

  final DashboardMetrics metrics;
  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = analytics?.revenueWinRatio.percent ??
        (metrics.revenueWinRatio * 100);

    return _CardShell(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              dashboardWidgetLabel(
                context,
                DashboardWidgetType.revenueWinRatio,
              ),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: DoughnutChart(
                progress: (percent / 100).clamp(0, 1),
                color: AppColors.secondary,
                size: 72,
                child: Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskStatusMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = [
      ('Done', 0.62, AppColors.accentGreen),
      ('In Progress', 0.28, AppColors.secondary),
      ('Blocked', 0.10, const Color(0xFFBA1A1A)),
    ];

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(context, DashboardWidgetType.taskStatus),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.$1, style: const TextStyle(fontSize: 10)),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.$2,
                      minHeight: 5,
                      color: item.$3,
                      backgroundColor:
                          scheme.surfaceContainerHighest.withValues(alpha: 0.6),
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

class _PriorityMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = [
      (l10n.widgetPriorityHigh, 8, const Color(0xFFBA1A1A)),
      (l10n.widgetPriorityMed, 11, AppColors.secondary),
      (l10n.widgetPriorityLow, 5, AppColors.accentGreen),
    ];

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(context, DashboardWidgetType.priorityMatrix),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: item.$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${item.$2}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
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

class _AttendanceGaugeMini extends StatelessWidget {
  const _AttendanceGaugeMini({required this.metrics});

  final DashboardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rate = metrics.attendancePresentRate;

    return _CardShell(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              dashboardWidgetLabel(
                context,
                DashboardWidgetType.attendanceGauge,
              ),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: DoughnutChart(
                progress: rate.clamp(0, 1),
                color: AppColors.accentGreen,
                size: 72,
                child: Text(
                  '${(rate * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
