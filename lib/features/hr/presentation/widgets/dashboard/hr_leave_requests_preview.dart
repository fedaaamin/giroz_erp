import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

class HrLeaveRequestsPreview extends StatelessWidget {
  const HrLeaveRequestsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = const [
      ('Elena Rodriguez', 'Annual', 'Pending'),
      ('Michael Chen', 'Sick', 'Approved'),
      ('Sara Ahmed', 'Unpaid', 'Pending'),
    ];

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.$1,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  hrDashboardText(context, item.$2),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.$3 == 'Pending'
                        ? AppColors.accentAmber.withValues(alpha: 0.15)
                        : AppColors.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    hrDashboardText(context, item.$3),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.$3 == 'Pending'
                          ? AppColors.accentAmber
                          : AppColors.accentGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
