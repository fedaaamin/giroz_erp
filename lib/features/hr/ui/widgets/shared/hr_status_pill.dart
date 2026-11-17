import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Check-in status pill used by employee dash + manager check-in card.
class HrStatusPill extends StatelessWidget {
  const HrStatusPill({
    super.key,
    required this.checkedIn,
    required this.label,
  });

  final bool checkedIn;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bg = checkedIn
        ? AppColors.secondary.withValues(alpha: 0.12)
        : AppColors.accentGreen.withValues(alpha: 0.14);
    final fg = checkedIn ? AppColors.secondary : AppColors.accentGreen;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
