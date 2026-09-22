import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/campaign_bar_chart_painter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/campaign_performance_labels.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CampaignBarChart extends StatelessWidget {
  const CampaignBarChart({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  static const fallbackColors = <Color>[
    Color(0xFFD32F2F),
    Color(0xFF1A2B3C),
    Color(0xFF5F9EA0),
    Color(0xFF0056D2),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final labels =
        campaigns.map((c) => campaignPerformanceShortLabel(l10n, c.id)).toList();
    final values = campaigns.map((c) => c.percent).toList();
    final colors = List<Color>.generate(campaigns.length, (i) {
      return Color(campaigns[i].startColor);
    });

    for (var i = 0; i < colors.length; i++) {
      if (i < fallbackColors.length && campaigns[i].startColor == 0) {
        colors[i] = fallbackColors[i];
      }
    }

    return SizedBox(
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                for (final tick in const ['100', '75', '50', '25', '0'])
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Text(
                        tick,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color:
                              scheme.onSurfaceVariant.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: CustomPaint(
                    painter: CampaignBarChartPainter(
                      values: values,
                      colors: colors.isEmpty ? fallbackColors : colors,
                      gridColor:
                          scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final label in labels)
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
