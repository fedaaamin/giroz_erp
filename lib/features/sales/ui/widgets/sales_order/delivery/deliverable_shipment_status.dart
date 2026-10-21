import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_status_option.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

const int partiallyShippedStatusId = 4;
const int fullyShippedStatusId = 5;

class DeliverableShipmentStatus extends StatelessWidget {
  const DeliverableShipmentStatus({
    super.key,
    required this.statusId,
    required this.onChanged,
  });

  final int statusId;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.shipmentStatus,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        DeliverableStatusOption(
          label: l10n.partiallyShipped,
          selected: statusId == partiallyShippedStatusId,
          onTap: () => onChanged(partiallyShippedStatusId),
        ),
        DeliverableStatusOption(
          label: l10n.fullyShipped,
          selected: statusId == fullyShippedStatusId,
          onTap: () => onChanged(fullyShippedStatusId),
        ),
      ],
    );
  }
}
