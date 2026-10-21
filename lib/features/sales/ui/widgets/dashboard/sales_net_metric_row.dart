import 'package:flutter/material.dart';

class SalesNetMetricRow extends StatelessWidget {
  const SalesNetMetricRow({
    super.key,
    required this.label,
    required this.value,
    required this.accent,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color accent;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: emphasize ? 36 : 28,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 14 : 13,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 18 : 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: emphasize ? accent : scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
