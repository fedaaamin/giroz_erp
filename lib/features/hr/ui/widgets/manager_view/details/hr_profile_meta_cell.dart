import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrProfileMetaCell extends StatelessWidget {
  const HrProfileMetaCell({
    super.key,
    required this.label,
    required this.value,
    required this.scheme,
    required this.isDark,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
