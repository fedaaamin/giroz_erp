import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';

class AddQuotationLineItemUnitDropdown extends StatelessWidget {
  const AddQuotationLineItemUnitDropdown({
    super.key,
    required this.itemId,
    required this.label,
    required this.units,
    required this.unitMeasureId,
    required this.onChanged,
  });

  final String itemId;
  final String label;
  final List<QuotationItemUnitOption> units;
  final String? unitMeasureId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SalesDropdownField<String>(
      key: ValueKey('uom_${itemId}_${units.length}'),
      label: label,
      value: unitMeasureId,
      enabled: units.isNotEmpty,
      items: [
        for (final unit in units)
          DropdownMenuItem(value: unit.id, child: Text(unit.name)),
      ],
      onChanged: onChanged,
    );
  }
}
