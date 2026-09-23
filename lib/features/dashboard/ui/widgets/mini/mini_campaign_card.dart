import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/mini/mini_card_shell.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';

class MiniCampaignCard extends StatelessWidget {
  const MiniCampaignCard({super.key, this.analytics});

  final CrmAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final campaigns = analytics?.campaigns ??
        const [
          CrmCampaign(
            id: 'instagram',
            percent: 78,
            startColor: 0xFFF06292,
            endColor: 0xFFD81B60,
            labelColor: 0xFF2170E4,
          ),
          CrmCampaign(
            id: 'facebook',
            percent: 62,
            startColor: 0xFF42A5F5,
            endColor: 0xFF0058BE,
            labelColor: 0xFF0058BE,
          ),
        ];

    return MiniCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dashboardWidgetLabel(
              context,
              DashboardWidgetType.campaignPerformance,
            ),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...campaigns.take(2).map((c) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Tooltip(
                          message: c.tooltipLabel,
                          waitDuration: const Duration(milliseconds: 300),
                          child: Text(
                            c.displayLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${c.percent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(c.labelColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: c.percent / 100,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: Color(c.endColor),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
