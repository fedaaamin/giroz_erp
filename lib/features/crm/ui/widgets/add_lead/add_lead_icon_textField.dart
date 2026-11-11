// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/textField_style.dart';

class AddLeadIconTextField extends StatelessWidget {
  const AddLeadIconTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.prefixText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.errorText,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final String? prefixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: addLeadFieldDecoration(
        context,
        hint: hint,
        icon: icon,
        prefixText: prefixText,
        errorText: errorText,
      ),
    );
  }
}
