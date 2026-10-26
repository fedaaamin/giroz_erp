import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddQuotationLineItemQuantityField extends StatelessWidget {
  const AddQuotationLineItemQuantityField({
    super.key,
    required this.label,
    required this.controller,
    required this.onEditingComplete,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onEditingComplete;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(labelText: label),
      onEditingComplete: onEditingComplete,
      onTapOutside: (_) => onEditingComplete(),
    );
  }
}
