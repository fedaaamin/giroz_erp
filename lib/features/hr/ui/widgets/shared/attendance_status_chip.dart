import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class AttendanceStatusChip extends StatelessWidget {
  const AttendanceStatusChip({
    super.key,
    required this.label,
    required this.onLeave,
  });

  final String label;
  final bool onLeave;

  @override
  Widget build(BuildContext context) {
    final background = onLeave
        ? const Color(0xFFFFF7ED)
        : const Color(0xFFEEF2FF);
    final foreground = onLeave
        ? const Color(0xFFC2410C)
        : AppColors.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}
