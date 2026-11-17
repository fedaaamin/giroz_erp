import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrPayslipAmt extends StatelessWidget {
  const HrPayslipAmt({
    super.key,
    required this.label,
    required this.value,
    required this.scheme,
    this.emphasize = false,
    this.tint,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool emphasize;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 18 : 16,
            fontWeight: FontWeight.w800,
            color: tint ?? (emphasize ? AppColors.secondary : null),
          ),
        ),
      ],
    );
  }
}
