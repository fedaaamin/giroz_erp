import 'package:flutter/material.dart';

class LeadInfoRow extends StatelessWidget {
  const LeadInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.underline = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: scheme.outline, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? scheme.onSurface,
                  decoration: underline ? TextDecoration.underline : null,
                  decorationColor: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
