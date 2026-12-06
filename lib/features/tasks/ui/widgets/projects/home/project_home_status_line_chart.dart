import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_hex_color.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeStatusLineChart extends StatelessWidget {
  const ProjectHomeStatusLineChart({super.key, required this.items});

  final List<TaskStatusDataItem> items;

  double get _maxY {
    var max = 0;
    for (final item in items) {
      if (item.count > max) max = item.count;
    }
    if (max <= 0) return 4;
    return (max + 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            l10n.noResults,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    final spots = <FlSpot>[
      for (var index = 0; index < items.length; index++)
        FlSpot(index.toDouble(), items[index].count.toDouble()),
    ];

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (items.length - 1).clamp(0, 100).toDouble(),
          minY: 0,
          maxY: _maxY,
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return [
                  for (final spot in touchedSpots)
                    LineTooltipItem(
                      '${items[spot.x.toInt()].statusName}\n${spot.y.toInt()}',
                      TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.onSurface,
                        fontSize: 12,
                      ),
                    ),
                ];
              },
            ),
          ),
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
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: scheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= items.length) {
                    return const SizedBox.shrink();
                  }
                  if (value != index.toDouble()) {
                    return const SizedBox.shrink();
                  }
                  final name = items[index].statusName;
                  final short = name.length <= 8
                      ? name
                      : '${name.substring(0, 7)}…';
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      short,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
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
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: AppColors.secondary,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) {
                  final accent =
                      projectHomeHexColor(items[index].statusBgColor) ??
                      AppColors.secondary;
                  return FlDotCirclePainter(
                    radius: 5,
                    color: accent,
                    strokeWidth: 2,
                    strokeColor: isDark ? scheme.surface : Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.28),
                    AppColors.secondary.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
