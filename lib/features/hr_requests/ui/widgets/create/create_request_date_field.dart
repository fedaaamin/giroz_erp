import 'package:flutter/material.dart';

class CreateRequestDateField extends StatelessWidget {
  const CreateRequestDateField({
    super.key,
    required this.decoration,
    required this.labelText,
    required this.displayText,
    required this.onTap,
  });

  final InputDecoration decoration;
  final String labelText;
  final String displayText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: decoration.copyWith(
          labelText: labelText,
          suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
        ),
        child: Text(displayText),
      ),
    );
  }
}
