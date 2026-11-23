import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class KpiDetailScoreMetric extends StatelessWidget {
  const KpiDetailScoreMetric({
    super.key,
    required this.label,
    required this.value,
    required this.accent,
    required this.emptyLabel,
    required this.isDark,
    required this.scheme,
  });

  final String label;
  final int? value;
  final Color accent;
  final String emptyLabel;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value == null ? emptyLabel : '$value',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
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
