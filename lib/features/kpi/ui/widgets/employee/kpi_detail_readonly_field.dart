import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class KpiDetailReadonlyField extends StatelessWidget {
  const KpiDetailReadonlyField({
    super.key,
    required this.label,
    required this.value,
    required this.emptyLabel,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final String emptyLabel;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final display = value.trim().isEmpty ? emptyLabel : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              display,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
