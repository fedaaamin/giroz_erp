import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_chip_tone.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_status_chip.dart';

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({
    super.key,
    required this.no,
    required this.date,
    required this.amount,
    required this.paid,
    required this.last,
    required this.l10n,
  });

  final String no;
  final String date;
  final double amount;
  final bool paid;
  final bool last;
  final TrackerL10n l10n;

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
            child: Icon(
              Icons.receipt_long,
              color: TrackerColors.textMuted,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(no, style: const TextStyle(fontWeight: FontWeight.w800)),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Money.format(amount),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              TrackerStatusChip(
                label: paid ? l10n.paid : l10n.hanging,
                tone: paid ? TrackerChipTone.success : TrackerChipTone.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
