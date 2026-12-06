import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_dashboard_header.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_panel.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_status_chart.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_status_grid.dart';

class ProjectHomeDashboardSection extends StatefulWidget {
  const ProjectHomeDashboardSection({
    super.key,
    required this.items,
    required this.isLoading,
    required this.onOpenFilter,
  });

  final List<TaskStatusDataItem> items;
  final bool isLoading;
  final VoidCallback onOpenFilter;

  @override
  State<ProjectHomeDashboardSection> createState() =>
      _ProjectHomeDashboardSectionState();
}

class _ProjectHomeDashboardSectionState
    extends State<ProjectHomeDashboardSection> {
  bool _showCircleChart = false;

  @override
  Widget build(BuildContext context) {
    return ProjectHomePanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProjectHomeDashboardHeader(
            showCircleChart: _showCircleChart,
            onToggleChart: () =>
                setState(() => _showCircleChart = !_showCircleChart),
            onOpenFilter: widget.onOpenFilter,
          ),
          const SizedBox(height: 12),
          if (widget.isLoading)
            const ProjectHomeStatusGrid(items: [], isLoading: true)
          else if (_showCircleChart)
            ProjectHomeStatusChart(items: widget.items)
          else
            ProjectHomeStatusGrid(items: widget.items, isLoading: false),
        ],
      ),
    );
  }
}
