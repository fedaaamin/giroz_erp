import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_price_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';

class AddQuotationLineItemPriceDropdown extends StatelessWidget {
  const AddQuotationLineItemPriceDropdown({
    super.key,
    required this.itemId,
    required this.label,
    required this.hint,
    required this.priceKey,
    required this.priceOptions,
    required this.customPriceKey,
    required this.customPriceLabel,
    required this.allowCustomPrice,
    required this.onChanged,
  });

  final String itemId;
  final String label;
  final String hint;
  final String? priceKey;
  final List<QuotationItemPriceOption> priceOptions;
  final String customPriceKey;
  final String customPriceLabel;
  final bool allowCustomPrice;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SalesDropdownField<String>(
      key: ValueKey('price_${itemId}_${priceOptions.length}'),
      label: label,
      value: priceKey,
      hint: hint,
      items: [
        for (final option in priceOptions)
          DropdownMenuItem(
            value: option.key,
            child: Text(
              '${option.label}: ${option.amount.toStringAsFixed(2)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (allowCustomPrice)
          DropdownMenuItem(value: customPriceKey, child: Text(customPriceLabel)),
      ],
      onChanged: onChanged,
    );
  }
}
