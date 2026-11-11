import 'package:flutter/material.dart';

class HrPayrollMetricTile extends StatelessWidget {
  const HrPayrollMetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.scheme,
    this.tint,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final Color? tint;
  final bool emphasize;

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
            fontSize: emphasize ? 17 : 14,
            fontWeight: FontWeight.w800,
            color: tint,
          ),
        ),
      ],
    );
  }
}
