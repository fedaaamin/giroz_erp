import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/dashboard/hr_profile_dashboard_pie_legend.dart';

class HrProfileDashboardAttendancePie extends StatelessWidget {
  const HrProfileDashboardAttendancePie({
    super.key,
    required this.data,
  });

  final DashboardPieChartData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = data.total;
    if (total <= 0) {
      return Text('—', style: TextStyle(color: scheme.onSurfaceVariant));
    }

    final slices = <({String label, int count, Color color})>[
      (label: 'On time', count: data.onTime, color: AppColors.accentGreen),
      (label: 'Late', count: data.late, color: AppColors.accentAmber),
      (label: 'Early', count: data.early, color: AppColors.secondary),
      (label: 'Overtime', count: data.overtime, color: AppColors.danger),
    ].where((slice) => slice.count > 0).toList(growable: false);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 42,
              sections: [
                for (final slice in slices)
                  PieChartSectionData(
                    value: slice.count.toDouble(),
                    color: slice.color,
                    radius: 46,
                    title: '${slice.count}',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        HrProfileDashboardPieLegend(slices: slices),
      ],
    );
  }
}
