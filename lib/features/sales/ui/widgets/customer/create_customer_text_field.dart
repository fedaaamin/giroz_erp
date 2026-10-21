import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';

class CreateCustomerTextField extends StatelessWidget {
  const CreateCustomerTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: salesFieldDecoration(
            context,
            hint: hint,
          ).copyWith(errorText: errorText),
        ),
      ],
    );
  }
}
