import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';

class CreateRequestTextField extends StatelessWidget {
  const CreateRequestTextField({
    super.key,
    required this.field,
    required this.controller,
    required this.decoration,
    required this.labelText,
  });

  final RequestTypeField field;
  final TextEditingController controller;
  final InputDecoration decoration;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    final prop = field.propertyName.toLowerCase();
    final multiline =
        prop.contains('detail') ||
        prop.contains('reason') ||
        prop.contains('description');

    return TextField(
      controller: controller,
      maxLines: multiline ? 3 : 1,
      decoration: decoration.copyWith(labelText: labelText),
    );
  }
}
