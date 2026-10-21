import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_quantity_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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
    final quantity = _quantityText(item.orderedQuantity);
    final unit = item.unitMeasureName.isEmpty ? '' : item.unitMeasureName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.orderedQuantityValue(quantity, unit),
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        DeliverableQuantityField(
          controller: controller,
          unitName: unit,
        ),
      ],
    );
  }
}

String _quantityText(double value) {
  if (value == value.roundToDouble()) {
    return NumberFormat('#,##0').format(value);
  }
  return NumberFormat('#,##0.###').format(value);
}
