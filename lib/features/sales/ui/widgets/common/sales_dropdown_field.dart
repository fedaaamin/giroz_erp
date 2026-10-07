import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';

class SalesDropdownField<T> extends StatelessWidget {
  const SalesDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final String? hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(label),
        ButtonTheme(
          alignedDropdown: true,
          child: DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            decoration: salesFieldDecoration(context, hint: hint),
            hint: hint == null
                ? null
                : Text(hint!, overflow: TextOverflow.ellipsis),
            items: items,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}
