import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/kpi_card_grid.dart';

class DetailedFavoriteKpiCard extends StatelessWidget {
  const DetailedFavoriteKpiCard({
    super.key,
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
