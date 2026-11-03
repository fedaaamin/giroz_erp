import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';

class AddQuotationLineItemTaxDropdown extends StatelessWidget {
  const AddQuotationLineItemTaxDropdown({
    super.key,
    required this.label,
    required this.taxes,
    required this.taxId,
    required this.onChanged,
    this.isTaxLocked = false,
  });

  final String label;
  final List<QuotationLookupOption> taxes;
  final String? taxId;
  final ValueChanged<String?> onChanged;
  final bool isTaxLocked;

  @override
  Widget build(BuildContext context) {
    return SalesDropdownField<String>(
      label: label,
      value: taxId,
      hint: label,
      enabled: taxes.isNotEmpty && !isTaxLocked,
      items: [
        for (final tax in taxes)
          if (tax.id.trim().isNotEmpty)
            DropdownMenuItem(
              value: tax.id,
              child: Text(
                tax.percentage > 0 ? '${tax.name} ' : tax.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
      onChanged: onChanged,
    );
  }
}
