import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_net_metric_row.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesNetPerformanceCard extends StatelessWidget {
  const SalesNetPerformanceCard({
    super.key,
    required this.totalSales,
    required this.returnsAmount,
    required this.netRevenue,
    this.showFavorite = true,
  });

  final double totalSales;
  final double returnsAmount;
  final double netRevenue;
  final bool showFavorite;

  static final _fmt = NumberFormat('#,##0.00', 'en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : AppColors.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.netPerformanceOverview,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              if (showFavorite)
                const WidgetFavoriteButton(
                  type: DashboardWidgetType.salesNetPerformance,
                ),
            ],
          ),
          const SizedBox(height: 20),
          SalesNetMetricRow(
            label: l10n.totalSalesSold,
            value: _fmt.format(totalSales),
            accent: AppColors.secondary,
          ),
          const SizedBox(height: 14),
          SalesNetMetricRow(
            label: l10n.returnsLabel,
            value: _fmt.format(returnsAmount),
            accent: AppColors.danger,
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 14),
          SalesNetMetricRow(
            label: l10n.deliveries,
            value: _fmt.format(netRevenue),
            accent: AppColors.accentGreen,
            emphasize: true,
          ),
        ],
      ),
    );
  }
}
