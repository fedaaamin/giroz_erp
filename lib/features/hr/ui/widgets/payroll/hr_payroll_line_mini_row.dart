import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrPayrollLineMiniRow extends StatelessWidget {
  const HrPayrollLineMiniRow({
    super.key,
    required this.label,
    required this.value,
    required this.scheme,
    this.bold = false,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 3, bottom: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.secondary : null,
            ),
          ),
        ],
      ),
    );
  }
}
