import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/tasks_kanban_status_rail.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/tasks_kanban_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/tasks_kanban_toolbar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBoardPane extends StatefulWidget {
  const TaskBoardPane({
    super.key,
    required this.tasks,
    required this.statuses,
    required this.draggingId,
    required this.onOpenDetails,
    required this.onOpenSubtasks,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onStatusAccept,
    this.onRefresh,
    this.onLoadMore,
    this.refreshing = false,
    this.loadingMore = false,
    this.hasMore = false,
  });

  final List<BoardTask> tasks;
  final List<TaskStatusSummary> statuses;
  final String? draggingId;
  final ValueChanged<BoardTask> onOpenDetails;
  final ValueChanged<BoardTask> onOpenSubtasks;
  final ValueChanged<BoardTask> onDragStarted;
  final VoidCallback onDragEnded;
  final void Function(String taskId, TaskStatusSummary status) onStatusAccept;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onLoadMore;
  final bool refreshing;
  final bool loadingMore;
  final bool hasMore;

  @override
  State<TaskBoardPane> createState() => _TaskBoardPaneState();
}

class _TaskBoardPaneState extends State<TaskBoardPane> {
  final GlobalKey<TasksKanbanStatusRailState> _railKey =
      GlobalKey<TasksKanbanStatusRailState>();
  int? _selectedStatusId;

  TaskStatusSummary? get _selectedStatus {
    final id = _selectedStatusId;
    if (id == null) return null;
    for (final status in widget.statuses) {
      if (status.id == id) return status;
    }
    return null;
  }

  List<BoardTask> get _visibleTasks {
    final id = _selectedStatusId;
    if (id == null) return widget.tasks;
    return widget.tasks.where((task) => task.statusId == id).toList();
  }

  String _statusTitle(TaskStatusSummary status, bool isArabic) {
    if (isArabic && status.nameAr.trim().isNotEmpty) {
      return status.nameAr.trim();
    }
    return status.name.trim();
  }

  bool _onScroll(ScrollNotification notification) {
    if (widget.onLoadMore == null || !widget.hasMore || widget.loadingMore) {
      return false;
    }
    if (notification is! ScrollUpdateNotification) return false;
    final metrics = notification.metrics;
    if (metrics.pixels < metrics.maxScrollExtent - 240) return false;
    widget.onLoadMore!();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final selected = _selectedStatus;
    final visible = _visibleTasks;
    final selectedTitle = selected == null
        ? null
        : _statusTitle(selected, isArabic);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              children: [
                TasksKanbanToolbar(
                  statusTitle: selectedTitle,
                  onClearStatus: () => setState(() => _selectedStatusId = null),
                ),
                if (selected != null)
                  TasksKanbanStatusSummary(
                    title: selectedTitle ?? '',
                    taskCount: selected.tasksCount,
                    accent: parseTaskApiColor(
                      selected.backGroundColor,
                      fallback: TaskBoardCard.statusColor(
                        TaskDashboardWidgetItem.mapStatus(selected.name),
                      ),
                    ),
                  ),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: AppPullRefresh(
                      refreshing: widget.refreshing,
                      showProgressLine: false,
                      onRefresh: () async {
                        await widget.onRefresh?.call();
                      },
                      child: visible.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                const SizedBox(height: 120),
                                Center(
                                  child: Text(
                                    l10n.noResults,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 8, 88),
                              itemCount:
                                  visible.length + (widget.loadingMore ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index >= visible.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                final task = visible[index];
                                return TaskBoardCard(
                                  key: ValueKey(task.id),
                                  task: task,
                                  onTap: () => widget.onOpenDetails(task),
                                  onSubtasks: () =>
                                      widget.onOpenSubtasks(task),
                                  onDragStarted: () =>
                                      widget.onDragStarted(task),
                                  onDragUpdate: (global) => _railKey
                                      .currentState
                                      ?.handleDragPointer(global),
                                  onDragEnded: () {
                                    _railKey.currentState?.stopAutoScroll();
                                    widget.onDragEnded();
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          TasksKanbanStatusRail(
            key: _railKey,
            statuses: widget.statuses,
            selectedStatusId: _selectedStatusId,
            dragging: widget.draggingId != null,
            onSelect: (status) {
              setState(() => _selectedStatusId = status.id);
            },
            onAccept: (task, status) {
              widget.onStatusAccept(task.id, status);
            },
          ),
        ],
      ),
    );
  }
}
