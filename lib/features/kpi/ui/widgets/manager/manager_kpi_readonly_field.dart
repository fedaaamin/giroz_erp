import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ManagerKpiReadonlyField extends StatelessWidget {
  const ManagerKpiReadonlyField({
    super.key,
    required this.label,
    required this.value,
    this.fillColor,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final Color? fillColor;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: fillColor ?? AppColors.onSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
      ),
      child: Text(
        value.trim().isEmpty ? '—' : value,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
