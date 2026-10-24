import 'package:flutter/material.dart';

class AddQuotationLineItemDiscountFields extends StatelessWidget {
  const AddQuotationLineItemDiscountFields({
    super.key,
    required this.valueLabel,
    required this.percentLabel,
    required this.valueController,
    required this.percentController,
    required this.onValueChanged,
    required this.onPercentChanged,
  });

  final String valueLabel;
  final String percentLabel;
  final TextEditingController valueController;
  final TextEditingController percentController;
  final ValueChanged<String> onValueChanged;
  final ValueChanged<String> onPercentChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: valueController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: valueLabel),
          onChanged: onValueChanged,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: percentController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: percentLabel),
          onChanged: onPercentChanged,
        ),
      ],
    );
  }
}
