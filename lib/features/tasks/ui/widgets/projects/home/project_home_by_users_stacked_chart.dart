import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_bar_groups.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_chart_legend.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_status_keys.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_by_users_x_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectHomeByUsersStackedChart extends StatelessWidget {
  const ProjectHomeByUsersStackedChart({
    super.key,
    required this.users,
    this.selectedUserIndex,
    this.onUserSelected,
  });

  final List<TaskStatusDataByUser> users;
  final int? selectedUserIndex;
  final ValueChanged<int>? onUserSelected;

  static const double _leftAxisReserved = 28;

  int? _userIndexFromLocalX(double localX, double chartWidth) {
    final plotWidth = chartWidth - _leftAxisReserved;
    if (plotWidth <= 0 || users.isEmpty) return null;

    final xInPlot = localX - _leftAxisReserved;
    if (xInPlot < 0 || xInPlot > plotWidth) return null;

    final index = (xInPlot / plotWidth * users.length).floor();
    if (index < 0 || index >= users.length) return null;
    return index;
  }

  void _openUserAt(int index) {
    final callback = onUserSelected;
    if (callback == null) return;
    callback(index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final statusKeys = projectHomeByUsersStatusKeys(users);
    final maxStack = projectHomeByUsersMaxStack(users);

    if (users.isEmpty || statusKeys.isEmpty || maxStack <= 0) {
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

    final chartWidth = (users.length * 56.0).clamp(280.0, 1200.0);
    final maxY = maxStack < 2 ? 2.0 : maxStack.toDouble();

    return Column(
      children: [
        ProjectHomeByUsersChartLegend(statuses: statusKeys),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: chartWidth,
            height: 280,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final index = _userIndexFromLocalX(
                  details.localPosition.dx,
                  chartWidth,
                );
                if (index == null) return;
                _openUserAt(index);
              },
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  minY: 0,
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
                        reservedSize: _leftAxisReserved,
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
                        reservedSize: 54,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 ||
                              index >= users.length ||
                              value != index.toDouble()) {
                            return const SizedBox.shrink();
                          }
                          final selected = selectedUserIndex == index;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onUserSelected == null
                                ? null
                                : () => _openUserAt(index),
                            child: ProjectHomeByUsersXLabel(
                              name: users[index].userName,
                              isSelected: selected,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: scheme.outlineVariant.withValues(alpha: 0.3),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: projectHomeByUsersBarGroups(
                    users: users,
                    statusKeys: statusKeys,
                    selectedUserIndex: selectedUserIndex,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
