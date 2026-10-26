import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_quantity_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliverableItemCard extends StatelessWidget {
  const DeliverableItemCard({
    super.key,
    required this.item,
    required this.controller,
  });

  final DeliverableOrderItem item;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ordered = salesLineQuantityText(
      enteredQuantity: item.enteredQuantity,
      enteredUnitName: item.enteredUnitMeasureName,
      enteredUnitId: item.enteredUnitMeasureId,
      storedQuantity: item.orderedQuantity,
      storedUnitName: item.unitMeasureName,
      storedUnitId: item.unitMeasureId,
    );
    final storedUnit = item.unitMeasureName.trim();
    final enteredName = item.enteredUnitMeasureName.trim().isEmpty
        ? storedUnit
        : item.enteredUnitMeasureName.trim();
    final orderedLabel = ordered.stored.isEmpty
        ? l10n.orderedQuantityValue(
            formatSalesQuantity(item.enteredQuantity),
            enteredName,
          )
        : '${l10n.orderedQuantityValue(formatSalesQuantity(item.enteredQuantity), enteredName)} (${ordered.stored})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          orderedLabel,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        DeliverableQuantityField(controller: controller, unitName: storedUnit),
      ],
    );
  }
}
