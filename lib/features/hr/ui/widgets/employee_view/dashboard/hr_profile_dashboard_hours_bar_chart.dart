import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:intl/intl.dart';

class HrProfileDashboardHoursBarChart extends StatelessWidget {
  const HrProfileDashboardHoursBarChart({
    super.key,
    required this.points,
  });

  final List<DashboardBarPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (points.isEmpty) {
      return Text(
        '—',
        style: TextStyle(color: scheme.onSurfaceVariant),
      );
    }

    final dayFmt = DateFormat('E');
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _maxY(points),
          barTouchData: const BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 10,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= points.length) {
                    return const SizedBox.shrink();
                  }
                  final date = points[index].date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      date == null ? '' : dayFmt.format(date),
                      style: TextStyle(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].totalHours,
                    width: 14,
                    borderRadius: BorderRadius.circular(6),
                    color: AppColors.secondary,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  double _maxY(List<DashboardBarPoint> points) {
    var maxHours = 0.0;
    for (final point in points) {
      if (point.totalHours > maxHours) maxHours = point.totalHours;
    }
    if (maxHours <= 0) return 8;
    return (maxHours * 1.2).ceilToDouble();
  }
}
