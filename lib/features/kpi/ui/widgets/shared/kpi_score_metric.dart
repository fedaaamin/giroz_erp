import 'package:flutter/material.dart';

/// Shared score label + value (emp list + manager cycle wrappers).
class KpiScoreMetric extends StatelessWidget {
  const KpiScoreMetric({
    super.key,
    required this.label,
    required this.value,
    required this.emptyLabel,
    this.labelColor,
    this.valueColor,
    this.fontSize = 18,
    this.centered = false,
  });

  final String label;
  final int? value;
  final String emptyLabel;
  final Color? labelColor;
  final Color? valueColor;
  final double fontSize;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: centered ? 1.0 : 0.5,
            color: (labelColor ?? scheme.onSurfaceVariant).withValues(
              alpha: centered ? 0.65 : 1,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value == null ? emptyLabel : '$value',
          maxLines: 1,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
