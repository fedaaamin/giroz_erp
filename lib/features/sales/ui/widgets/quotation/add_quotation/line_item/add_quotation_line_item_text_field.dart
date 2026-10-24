import 'package:flutter/material.dart';

class AddQuotationLineItemTextField extends StatelessWidget {
  const AddQuotationLineItemTextField({
    super.key,
    required this.label,
    required this.controller,
  });

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
    );
  }
}
