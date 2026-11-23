import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class RevenueWinRatioChart extends StatelessWidget {
  const RevenueWinRatioChart({
    super.key,
    required this.percent,
    required this.progressColor,
    required this.trackColor,
  });

  final double percent;
  final Color progressColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final win = percent.clamp(0.0, 100.0);
    final rest = (100 - win).clamp(0.01, 100.0);

    return PieChart(
      PieChartData(
        startDegreeOffset: -90,
        sectionsSpace: 0,
        centerSpaceRadius: 34,
        sections: [
          PieChartSectionData(
            value: win <= 0 ? 0.01 : win,
            color: progressColor,
            radius: 12,
            showTitle: false,
          ),
          PieChartSectionData(
            value: rest,
            color: trackColor,
            radius: 12,
            showTitle: false,
          ),
        ],
        pieTouchData: PieTouchData(enabled: false),
      ),
    );
  }
}
