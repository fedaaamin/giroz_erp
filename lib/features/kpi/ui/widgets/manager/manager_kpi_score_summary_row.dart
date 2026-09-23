import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ManagerKpiScoreSummaryRow extends StatelessWidget {
  const ManagerKpiScoreSummaryRow({
    super.key,
    required this.label,
    required this.value,
    required this.isDark,
    required this.scheme,
  });

  final String label;
  final String value;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
