import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/revenue_win_deal_row.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/revenue_win_ratio_chart.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../../../data/models/dashboard_crm/crm_revenue_win_ratio.dart';

class RevenueWinRatioCard extends StatelessWidget {
  const RevenueWinRatioCard({super.key, required this.ratio});

  final CrmRevenueWinRatio ratio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F2687).withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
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
                  l10n.crmRevenueWinRatio,
                  style: TextStyle(
                    fontSize: 18,
                    height: 24 / 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.revenueWinRatio,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RevenueWinRatioChart(
                      percent: ratio.percent,
                      progressColor: const Color(0xFF2170E4),
                      trackColor: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.03),
                    ),
                    Text(
                      '${ratio.percent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  children: [
                    RevenueWinDealRow(
                      label: l10n.crmDealsWon,
                      value: ratio.dealsWon,
                      dotColor: const Color(0xFF2170E4),
                      muted: false,
                    ),
                    const SizedBox(height: 16),
                    RevenueWinDealRow(
                      label: l10n.crmDealsLost,
                      value: ratio.dealsLost,
                      dotColor: isDark
                          ? scheme.outlineVariant
                          : const Color(0xFFE2E8F0),
                      muted: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
