import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';

class CreateCustomerLookupField extends StatelessWidget {
  const CreateCustomerLookupField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String? value;
  final List<QuotationLookupOption> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SalesDropdownField<String>(
      label: label,
      hint: hint,
      value: _selectedId(),
      items: [
        for (final option in options)
          if (option.id.trim().isNotEmpty)
            DropdownMenuItem(
              value: option.id,
              child: Text(option.name, overflow: TextOverflow.ellipsis),
            ),
      ],
      onChanged: onChanged,
    );
  }

  String? _selectedId() {
    final current = value?.trim() ?? '';
    if (current.isEmpty) return null;
    for (final option in options) {
      if (option.id == current) return current;
    }
    return null;
  }
}
