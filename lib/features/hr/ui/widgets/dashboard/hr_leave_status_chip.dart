import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_text.dart';

class HrLeaveStatusChip extends StatelessWidget {
  const HrLeaveStatusChip({
    super.key,
    required this.status,
    required this.statusCode,
  });

  final String status;
  final String statusCode;

  @override
  Widget build(BuildContext context) {
    final isWarning = statusCode.toLowerCase() == 'warning' ||
        status.toLowerCase() == 'pending';
    final color = isWarning ? AppColors.accentAmber : AppColors.accentGreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        hrDashboardText(context, status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
