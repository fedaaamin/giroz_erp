import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateRequestNumberField extends StatelessWidget {
  const CreateRequestNumberField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.labelText,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      decoration: decoration.copyWith(labelText: labelText),
    );
  }
}
