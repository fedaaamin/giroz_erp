import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// One visits/tasks/safe cell inside [JourneySummaryBar].
class JourneySummaryMetric extends StatelessWidget {
  const JourneySummaryMetric({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark
                ? scheme.onSurfaceVariant
                : AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
