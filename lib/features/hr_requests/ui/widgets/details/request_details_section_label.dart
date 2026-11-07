import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class RequestDetailsSectionLabel extends StatelessWidget {
  const RequestDetailsSectionLabel({
    super.key,
    required this.label,
    required this.accent,
  });

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isDark
                ? Theme.of(context).colorScheme.onSurface
                : AppColors.secondary,
          ),
        ),
      ],
    );
  }
}
