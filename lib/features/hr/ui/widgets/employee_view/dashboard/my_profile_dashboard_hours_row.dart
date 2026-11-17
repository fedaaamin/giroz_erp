import 'package:flutter/material.dart';

class MyProfileDashboardHoursRow extends StatelessWidget {
  const MyProfileDashboardHoursRow({
    super.key,
    required this.label,
    required this.actual,
    required this.requiredHours,
    required this.accent,
  });

  final String label;
  final double actual;
  final double requiredHours;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = requiredHours <= 0
        ? 0.0
        : (actual / requiredHours).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              '${_fmt(actual)} / ${_fmt(requiredHours)}h',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: accent.withValues(alpha: 0.12),
            color: accent,
          ),
        ),
      ],
    );
  }

  String _fmt(double value) {
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }
}
