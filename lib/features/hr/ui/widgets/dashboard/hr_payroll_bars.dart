import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_overview.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_text.dart';

class HrPayrollBars extends StatelessWidget {
  const HrPayrollBars({super.key, this.items = const []});

  final List<HrDepartmentPayrollItem> items;

  static const _colors = [
    AppColors.danger,
    AppColors.onSurface,
    AppColors.accentAmber,
    AppColors.secondary,
    AppColors.accentGreen,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            hrDashboardText(context, 'No payroll data'),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(items.length, (i) {
          final item = items[i];
          final heightFactor = (item.percentage / 100).clamp(0.05, 1.0);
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
                        message: item.totalPayrollFormatted,
                        child: FractionallySizedBox(
                          heightFactor: heightFactor,
                          widthFactor: 0.65,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _colors[i % _colors.length],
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
                    hrDashboardText(context, item.departmentName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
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
