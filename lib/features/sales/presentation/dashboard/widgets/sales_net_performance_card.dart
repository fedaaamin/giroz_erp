import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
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
          _MetricRow(
            label: l10n.totalSalesSold,
            value: _fmt.format(totalSales),
            accent: AppColors.secondary,
          ),
          const SizedBox(height: 14),
          _MetricRow(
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
          _MetricRow(
            label: l10n.netRevenue,
            value: _fmt.format(netRevenue),
            accent: AppColors.accentGreen,
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.accent,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: emphasize ? 36 : 28,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 14 : 13,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 18 : 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: emphasize ? accent : scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
