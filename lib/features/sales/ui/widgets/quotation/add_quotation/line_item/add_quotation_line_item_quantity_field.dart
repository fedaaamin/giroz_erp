import 'package:flutter/material.dart';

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
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      onEditingComplete: onEditingComplete,
      onTapOutside: (_) => onEditingComplete(),
    );
  }
}
