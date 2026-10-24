import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_chips.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_dropdown.dart';

class SalesFilterLookupField extends StatelessWidget {
  const SalesFilterLookupField({
    super.key,
    required this.label,
    required this.hint,
    required this.allLabel,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String allLabel;
  final String? value;
  final List<QuotationLookupOption> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFilterSectionTitle(label),
        const SizedBox(height: 10),
        OrdersAdvancedSearchDropdown<String?>(
          value: value,
          hint: hint,
          items: _items(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  List<DropdownMenuItem<String?>> _items() {
    final seen = <String>{};
    return [
      DropdownMenuItem<String?>(value: null, child: Text(allLabel)),
      for (final option in options)
        if (option.id.isNotEmpty && seen.add(option.id))
          DropdownMenuItem<String?>(value: option.id, child: Text(option.name)),
    ];
  }
}
