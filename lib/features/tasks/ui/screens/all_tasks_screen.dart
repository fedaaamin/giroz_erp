import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_task_list_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_tasks_empty_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_tasks_status_chips.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum TaskQuickAction { edit, changeStatus, assignUsers, delete }

/// Filtered list view — count tiles + timeline rows.
class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({
    super.key,
    required this.tasks,
    this.statuses = const [],
    this.statusesTotalCount = 0,
    this.onEdit,
    this.onChangeStatus,
    this.onAssignUsers,
    this.onDelete,
    this.onOpenTask,
    this.onRefresh,
    this.onLoadMore,
    this.refreshing = false,
    this.loadingMore = false,
    this.hasMore = false,
  });

  final List<BoardTask> tasks;
  final List<TaskStatusSummary> statuses;
  final int statusesTotalCount;
  final ValueChanged<BoardTask>? onEdit;
  final ValueChanged<BoardTask>? onChangeStatus;
  final ValueChanged<BoardTask>? onAssignUsers;
  final ValueChanged<BoardTask>? onDelete;
  final Future<void> Function(BoardTask task)? onOpenTask;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onLoadMore;
  final bool refreshing;
  final bool loadingMore;
  final bool hasMore;

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  int? _filterStatusId;
  TaskBoardStatus? _legacyFilter;

  List<BoardTask> get _visible {
    if (widget.statuses.isNotEmpty) {
      final statusId = _filterStatusId;
      if (statusId == null) return widget.tasks;
      return widget.tasks.where((t) => t.statusId == statusId).toList();
    }
    final filter = _legacyFilter;
    if (filter == null) return widget.tasks;
    return widget.tasks.where((t) => t.status == filter).toList();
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

  Future<void> _openDetails(BoardTask task) async {
    if (widget.onOpenTask != null) {
      await widget.onOpenTask!(task);
      return;
    }
    await Navigator.of(context).push<TaskDetailsResult>(
      MaterialPageRoute(
        builder: (_) => TaskDetailsPage(taskId: task.id, task: task),
      ),
    );
  }

  void _onQuickAction(BoardTask task, TaskQuickAction action) {
    switch (action) {
      case TaskQuickAction.edit:
        widget.onEdit?.call(task);
      case TaskQuickAction.changeStatus:
        widget.onChangeStatus?.call(task);
      case TaskQuickAction.assignUsers:
        widget.onAssignUsers?.call(task);
      case TaskQuickAction.delete:
        widget.onDelete?.call(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final visible = _visible;

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: AppPullRefresh(
        refreshing: widget.refreshing,
        showProgressLine: false,
        onRefresh: () async {
          await widget.onRefresh?.call();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 58,
                child: AllTasksStatusChips(
                  statuses: widget.statuses,
                  statusesTotalCount: widget.statusesTotalCount,
                  tasks: widget.tasks,
                  selectedStatusId: _filterStatusId,
                  selectedLegacyStatus: _legacyFilter,
                  onSelectStatusId: (id) {
                    setState(() {
                      _filterStatusId = id;
                      _legacyFilter = null;
                    });
                  },
                  onSelectLegacyStatus: (status) {
                    setState(() {
                      _legacyFilter = status;
                      _filterStatusId = null;
                    });
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  l10n.tasksCount(visible.length),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: isDark
                        ? Colors.white38
                        : AppColors.onSurfaceVariant.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
            if (visible.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: AllTasksEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 88),
                sliver: SliverList.separated(
                  itemCount: visible.length + (widget.loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    if (i >= visible.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        ),
                      );
                    }
                    final task = visible[i];
                    return AllTaskListCard(
                      key: ValueKey('${task.id}-${task.statusId}'),
                      task: task,
                      onTap: () => _openDetails(task),
                      onQuickAction: (action) => _onQuickAction(task, action),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
