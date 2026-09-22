import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';

class HrPayslipBars extends StatelessWidget {
  const HrPayslipBars({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const groups = [
      [0.60, 0.45, 0.15],
      [0.62, 0.47, 0.10],
      [0.75, 0.55, 0.35],
      [0.58, 0.42, 0.12],
    ];
    const labels = ['JAN', 'FEB', 'MAR', 'APR'];
    const colors = [
      AppColors.danger,
      AppColors.accentGreen,
      AppColors.accentAmber,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(groups.length, (i) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (j) {
                          final barW =
                              (constraints.maxWidth / 3).clamp(4.0, 10.0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              width: barW,
                              height: constraints.maxHeight * groups[i][j],
                              decoration: BoxDecoration(
                                color: colors[j],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hrDashboardText(context, labels[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class HrPayslipLegend extends StatelessWidget {
  const HrPayslipLegend({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              t,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        );

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        item(AppColors.danger, hrDashboardText(context, 'Gross Salary')),
        item(AppColors.accentGreen, hrDashboardText(context, 'Net Salary')),
        item(AppColors.accentAmber, hrDashboardText(context, 'Bonuses')),
      ],
    );
  }
}
