import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

class HrPayrollBars extends StatelessWidget {
  const HrPayrollBars({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const labels = ['Finance', 'HR', 'Sales', 'Eng'];
    const tips = ['\$75k', '\$185k', '\$120k', '\$145k'];
    const heights = [0.35, 0.85, 0.55, 0.65];
    const colors = [
      AppColors.danger,
      AppColors.onSurface,
      AppColors.accentAmber,
      AppColors.secondary,
    ];

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(labels.length, (i) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Tooltip(
                        message: tips[i],
                        child: FractionallySizedBox(
                          heightFactor: heights[i],
                          widthFactor: 0.65,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors[i],
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hrDashboardText(context, labels[i]),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
