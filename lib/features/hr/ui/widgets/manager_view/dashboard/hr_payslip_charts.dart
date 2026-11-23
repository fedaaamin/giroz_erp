import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipBars extends StatelessWidget {
  const HrPayslipBars({
    super.key,
    required this.scheme,
    this.monthlyData = const [],
  });

  final ColorScheme scheme;
  final List<HrPayslipMonthlyData> monthlyData;

  static const _colors = [
    AppColors.danger,
    AppColors.accentGreen,
    AppColors.accentAmber,
  ];

  static final _monthFmt = DateFormat.MMM();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (monthlyData.isEmpty) {
      return Center(
        child: Text(
          l10n.hrDashboardNoPayslipData,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    var maxValue = 0.0;
    for (final row in monthlyData) {
      maxValue = [
        maxValue,
        row.grossSalary,
        row.netSalary,
        row.bonuses,
      ].reduce((a, b) => a > b ? a : b);
    }
    if (maxValue <= 0) maxValue = 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(monthlyData.length, (i) {
        final row = monthlyData[i];
        final values = [row.grossSalary, row.netSalary, row.bonuses];
        final label = row.month > 0
            ? _monthFmt
                  .format(DateTime(row.year == 0 ? 2026 : row.year, row.month))
                  .toUpperCase()
            : row.monthName;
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
                          final barW = (constraints.maxWidth / 3).clamp(
                            4.0,
                            10.0,
                          );
                          final factor = (values[j] / maxValue).clamp(0.0, 1.0);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Container(
                              width: barW,
                              height: constraints.maxHeight * factor,
                              decoration: BoxDecoration(
                                color: _colors[j],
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
                  label.mock(context),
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
    final l10n = AppLocalizations.of(context);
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
        item(AppColors.danger, l10n.grossSalary),
        item(AppColors.accentGreen, l10n.netSalary),
        item(AppColors.accentAmber, l10n.bonuses),
      ],
    );
  }
}
