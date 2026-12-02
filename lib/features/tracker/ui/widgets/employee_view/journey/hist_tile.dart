import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

class HistTile extends StatelessWidget {
  const HistTile({
    super.key,
    required this.icon,
    required this.title,
    required this.date,
    required this.last,
    this.amount,
  });

  final IconData icon;
  final String title;
  final String date;
  final double? amount;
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
              color: TrackerColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: TrackerColors.primary, size: 20),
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
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (amount != null)
            Text(
              Money.format(amount!),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
        ],
      ),
    );
  }
}
