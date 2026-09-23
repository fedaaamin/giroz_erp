import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrAttendanceDurationBadge extends StatelessWidget {
  const HrAttendanceDurationBadge({
    super.key,
    required this.duration,
    required this.flagged,
  });

  final String duration;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = flagged
        ? AppColors.danger.withValues(alpha: 0.12)
        : const Color(0xFFE7EEFF);
    final fg = flagged ? AppColors.danger : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            flagged ? Icons.priority_high_rounded : Icons.timer_outlined,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              duration,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: flagged ? FontWeight.w800 : FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
