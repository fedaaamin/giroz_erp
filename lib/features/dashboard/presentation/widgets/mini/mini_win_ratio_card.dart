import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/doughnut_chart.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/mini/mini_card_shell.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';

class MiniWinRatioCard extends StatelessWidget {
  const MiniWinRatioCard({super.key, required this.metrics, this.analytics});

  final DashboardMetrics metrics;
  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent =
        analytics?.revenueWinRatio.percent ?? (metrics.revenueWinRatio * 100);

    return MiniCardShell(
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
