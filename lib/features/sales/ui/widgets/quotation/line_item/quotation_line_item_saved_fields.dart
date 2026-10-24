import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationLineItemSavedFields extends StatelessWidget {
  const QuotationLineItemSavedFields({super.key, required this.item});

  final SalesOrderLineItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dimensions = item.dimensionsText.trim();
    final additionalInfo = item.additionalInfo.trim();
    if (dimensions.isEmpty && additionalInfo.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dimensions.isNotEmpty) ...[
          const SizedBox(height: 12),
          QuotationDetailsFieldCell(
            icon: Icons.straighten_outlined,
            label: l10n.dimensions,
            value: dimensions,
          ),
        ],
        if (additionalInfo.isNotEmpty) ...[
          const SizedBox(height: 12),
          QuotationDetailsFieldCell(
            icon: Icons.notes_outlined,
            label: l10n.additionalInfo,
            value: additionalInfo,
          ),
        ],
      ],
    );
  }
}
