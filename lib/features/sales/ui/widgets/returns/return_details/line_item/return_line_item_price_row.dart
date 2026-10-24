import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';

class ReturnLineItemPriceRow extends StatelessWidget {
  const ReturnLineItemPriceRow({
    super.key,
    required this.quantityLabel,
    required this.quantityValue,
    required this.priceLabel,
    required this.priceValue,
  });

  final String quantityLabel;
  final String quantityValue;
  final String priceLabel;
  final String priceValue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: QuotationDetailsFieldCell(
            icon: Icons.inventory_2_outlined,
            label: quantityLabel,
            value: quantityValue,
          ),
        ),
        Container(
          width: 1,
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
        Expanded(
          child: QuotationDetailsFieldCell(
            icon: Icons.sell_outlined,
            label: priceLabel,
            value: priceValue,
          ),
        ),
      ],
    );
  }
}
