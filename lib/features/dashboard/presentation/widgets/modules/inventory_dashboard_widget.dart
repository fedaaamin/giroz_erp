import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/charts/bar_chart_painter.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class InventoryDashboardWidget extends StatelessWidget {
  const InventoryDashboardWidget({super.key, required this.metrics});

  final DashboardMetrics metrics;

  static const _blue = Color(0xFF0058BE);
  static const _teal = Color(0xFF009668);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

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
              Text(
                l10n.stockFlow,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomPaint(
                  painter: BarChartPainter(
                    values: metrics.stockFlow,
                    colors: const [_blue, _teal],
                  ),
                ),
              ),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.lowStockAlerts,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              ...metrics.lowStockItems.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.withValues(alpha: 0.15),
                    child: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  ),
                  title: Text(item.name),
                  subtitle: Text('${item.quantity} / ${item.threshold}'),
                  dense: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
