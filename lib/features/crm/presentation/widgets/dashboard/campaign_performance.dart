import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/campaign_bar_chart.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/campaign_progress_list.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CampaignPerformance extends StatefulWidget {
  const CampaignPerformance({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  @override
  State<CampaignPerformance> createState() => _CampaignPerformanceState();
}

class _CampaignPerformanceState extends State<CampaignPerformance> {
  bool _barChartMode = false;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.crmCampaignPerformance,
                      style: TextStyle(
                        fontSize: 18,
                        height: 24 / 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    if (_barChartMode) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.crmCampaignBreakdown,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.campaignPerformance,
              ),
              IconButton(
                tooltip: _barChartMode
                    ? l10n.crmCampaignPerformance
                    : l10n.crmCampaignBreakdown,
                onPressed: () => setState(() => _barChartMode = !_barChartMode),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                style: IconButton.styleFrom(
                  minimumSize: const Size(32, 32),
                  maximumSize: const Size(32, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: _barChartMode
                      ? AppColors.secondary
                      : scheme.onSurfaceVariant,
                ),
                icon: Icon(
                  _barChartMode ? Icons.view_list_rounded : Icons.equalizer,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _barChartMode
                ? CampaignBarChart(
                    key: const ValueKey('bar'),
                    campaigns: widget.campaigns,
                  )
                : CampaignProgressList(
                    key: const ValueKey('list'),
                    campaigns: widget.campaigns,
                  ),
          ),
        ],
      ),
    );
  }
}
