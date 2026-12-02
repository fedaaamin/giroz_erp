import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Number badge, customer info and reorder/remove buttons of a stop.
class ItineraryStopHeader extends StatelessWidget {
  const ItineraryStopHeader({
    super.key,
    required this.position,
    required this.stopCount,
    required this.customerId,
    required this.customer,
    required this.isTopDebt,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final int position;
  final int stopCount;
  final String customerId;
  final Customer? customer;
  final bool isTopDebt;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final detailLine = [
      customer?.areaLabel(l10n.isAr) ?? '',
      customer?.address ?? '',
    ].where((text) => text.isNotEmpty).join(' · ');
    final balanceColor = isTopDebt
        ? TrackerColors.danger
        : TrackerColors.textMuted;
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: isTopDebt
              ? TrackerColors.danger
              : TrackerColors.primarySoft,
          child: isTopDebt
              ? const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 18,
                )
              : Text(
                  '${position + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: TrackerColors.primary,
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isTopDebt)
                Text(
                  l10n.topOutstanding,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: TrackerColors.danger,
                  ),
                ),
              Text(
                customer?.label(l10n.isAr) ?? customerId,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                detailLine,
                style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
              ),
              Text(
                Money.format(customer?.balance ?? 0),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: balanceColor,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: position == 0 ? null : onMoveUp,
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          onPressed: position == stopCount - 1 ? null : onMoveDown,
          icon: const Icon(Icons.arrow_downward),
        ),
        IconButton(
          tooltip: l10n.removeStop,
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline, color: TrackerColors.danger),
        ),
      ],
    );
  }
}
