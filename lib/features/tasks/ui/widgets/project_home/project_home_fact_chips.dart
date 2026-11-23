import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ProjectHomeFactChips extends StatelessWidget {
  const ProjectHomeFactChips({
    super.key,
    required this.labels,
    required this.accent,
  });

  final List<String> labels;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final label in labels)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: accent.withValues(alpha: isDark ? 0.18 : 0.1),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
      ],
    );
  }
}
