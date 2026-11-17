import 'package:flutter/material.dart';

class HrPayslipYMetric extends StatelessWidget {
  const HrPayslipYMetric({
    super.key,
    required this.label,
    required this.value,
    this.small = false,
  });

  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: small ? 10 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: small ? 13 : 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
