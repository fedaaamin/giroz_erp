import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_stat_card.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';

class MiniKpiCard extends StatelessWidget {
  const MiniKpiCard({
    super.key,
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
    return MiniStatCard(
      title: dashboardWidgetLabel(context, type),
      value: kpi?.value ?? fallbackValue,
      subtitle: kpi?.trendLabel ?? fallbackTrend,
      icon: icon,
      accent: accent,
    );
  }
}
