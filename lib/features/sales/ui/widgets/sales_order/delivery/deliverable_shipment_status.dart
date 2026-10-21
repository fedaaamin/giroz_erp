import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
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

class DeliverableStatusOption extends StatelessWidget {
  const DeliverableStatusOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? AppColors.secondary : scheme.outline,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
