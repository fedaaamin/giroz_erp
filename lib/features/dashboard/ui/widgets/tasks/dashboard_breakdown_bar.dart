import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class DashboardBreakdownBar extends StatelessWidget {
  const DashboardBreakdownBar({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  final String label;
  final double value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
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
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.onSurface,
                ),
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor:
                isDark ? Colors.white12 : const Color(0xFFE5E7EB),
            color: color,
          ),
        ),
      ],
    );
  }
}
