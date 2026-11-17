import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Shared KPI status pill (employee list + manager cards/header).
class KpiStatusChip extends StatelessWidget {
  const KpiStatusChip({
    super.key,
    required this.statusName,
  });

  final String statusName;

  @override
  Widget build(BuildContext context) {
    if (statusName.trim().isEmpty) return const SizedBox.shrink();
    final colors = _statusColors(statusName);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        statusName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.$2,
        ),
      ),
    );
  }

  (Color, Color) _statusColors(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('confirmed')) {
      return (const Color(0xFFF0FDF4), const Color(0xFF16A34A));
    }
    if (lower.contains('manager')) {
      return (const Color(0xFFEEF2FF), AppColors.secondary);
    }
    if (lower.contains('hr')) {
      return (const Color(0xFFF0F9FF), const Color(0xFF0369A1));
    }
    return (const Color(0xFFFFF7ED), const Color(0xFFC2410C));
  }
}
