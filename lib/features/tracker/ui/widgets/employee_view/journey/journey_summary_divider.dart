import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Thin vertical rule between summary metrics.
class JourneySummaryDivider extends StatelessWidget {
  const JourneySummaryDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: isDark
          ? scheme.outlineVariant.withValues(alpha: 0.4)
          : AppColors.outlineVariant.withValues(alpha: 0.7),
    );
  }
}
