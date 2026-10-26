import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReturnLineItemSummary extends StatelessWidget {
  const ReturnLineItemSummary({
    super.key,
    required this.item,
    required this.money,
  });

  final ReturnLineItem item;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final quantityText = _returnQuantityLabel(item);

    return Row(
      children: [
        Expanded(
          child: Text(
            '${l10n.returnedQuantity}: $quantityText',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ),
        Text(
          money.format(item.total),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}

String _returnQuantityLabel(ReturnLineItem item) {
  return salesLineQuantityText(
    enteredQuantity: item.enteredQuantity,
    enteredUnitName: item.enteredUnitMeasureName,
    enteredUnitId: item.enteredUnitMeasureId,
    storedQuantity: item.quantity,
    storedUnitName: item.unit,
    storedUnitId: item.unitMeasureId,
  ).combined;
}
