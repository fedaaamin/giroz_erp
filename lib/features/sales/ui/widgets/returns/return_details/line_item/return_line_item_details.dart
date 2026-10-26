import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/line_item/quotation_line_item_detail_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_price_row.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReturnLineItemDetails extends StatelessWidget {
  const ReturnLineItemDetails({
    super.key,
    required this.item,
    required this.money,
  });

  final ReturnLineItem item;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = item.issueNote?.trim();
    final quantity = salesLineQuantityText(
      enteredQuantity: item.enteredQuantity,
      enteredUnitName: item.enteredUnitMeasureName,
      enteredUnitId: item.enteredUnitMeasureId,
      storedQuantity: item.quantity,
      storedUnitName: item.unit,
      storedUnitId: item.unitMeasureId,
    ).combined;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            note,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        ReturnLineItemPriceRow(
          quantityLabel: l10n.returnedQuantity,
          quantityValue: quantity,
          priceLabel: l10n.unitPrice,
          priceValue: money.format(item.unitPrice),
        ),
        const SizedBox(height: 12),
        QuotationLineItemDetailRow(
          label: l10n.deliveredQuantity,
          value: returnQuantityText(item.deliveredQuantity),
          isFirst: true,
        ),

        QuotationLineItemDetailRow(
          label: l10n.totalAmount,
          value: money.format(item.total),
          isFirst: false,
          emphasize: true,
        ),
      ],
    );
  }
}
