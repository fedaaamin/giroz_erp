import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.inbound,
    required this.title,
    required this.subtitle,
    required this.qtyLabel,
    required this.note,
    required this.last,
  });

  final bool inbound;
  final String title;
  final String subtitle;
  final String qtyLabel;
  final String note;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: TrackerColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: inbound
                  ? TrackerColors.primarySoft
                  : TrackerColors.successSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              inbound ? Icons.arrow_upward : Icons.arrow_downward,
              color: inbound ? TrackerColors.primary : TrackerColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                qtyLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: inbound ? TrackerColors.primary : TrackerColors.danger,
                ),
              ),
              Text(
                note,
                style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
