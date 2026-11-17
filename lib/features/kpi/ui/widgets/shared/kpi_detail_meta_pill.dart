import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class KpiDetailMetaPill extends StatelessWidget {
  const KpiDetailMetaPill({
    super.key,
    required this.text,
    required this.isDark,
    required this.scheme,
  });

  final String text;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.5)
            : AppColors.backgroundDeep,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
