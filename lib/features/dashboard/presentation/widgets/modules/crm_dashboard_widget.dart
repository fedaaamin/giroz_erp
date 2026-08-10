import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/doughnut_chart.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CRMDashboardWidget extends StatelessWidget {
  const CRMDashboardWidget({super.key, required this.metrics});

  final DashboardMetrics metrics;

  static const _blue = Color(0xFF0058BE);
  static const _teal = Color(0xFF009668);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final maxCount = metrics.leadsByStage
        .map((e) => e.count)
        .fold<int>(1, (a, b) => a > b ? a : b);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.leadsPipeline,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const WidgetFavoriteButton(
                    type: DashboardWidgetType.salesStagesRadial,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...metrics.leadsByStage.map((stage) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(stage.label)),
                          Text(
                            '${stage.count}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: stage.count / maxCount,
                          minHeight: 8,
                          color: _blue,
                          backgroundColor: _blue.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.conversionRate,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const WidgetFavoriteButton(
                          type: DashboardWidgetType.rateKpi,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(metrics.conversionRate * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _teal,
                          ),
                    ),
                  ],
                ),
              ),
              DoughnutChart(
                progress: metrics.conversionRate,
                color: _blue,
                child: const Icon(Icons.handshake_outlined, color: _blue, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
