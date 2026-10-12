import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/dashboard_crm/crm_campaign_dashboard.dart';

class CampaignProgressList extends StatelessWidget {
  const CampaignProgressList({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);

    return Column(
      children: [
        for (var i = 0; i < campaigns.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Tooltip(
            message: campaigns[i].tooltipLabel,
            waitDuration: const Duration(milliseconds: 300),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        campaigns[i].displayLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${campaigns[i].percent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(campaigns[i].endColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (campaigns[i].percent / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: track,
                    color: Color(campaigns[i].endColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
