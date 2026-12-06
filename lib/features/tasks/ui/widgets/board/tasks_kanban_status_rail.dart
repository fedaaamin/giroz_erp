import 'dart:async';

import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/tasks_kanban_rail_overflow_hint.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/tasks_kanban_status_drop_target.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';

class TasksKanbanStatusRail extends StatefulWidget {
  const TasksKanbanStatusRail({
    super.key,
    required this.statuses,
    required this.selectedStatusId,
    required this.dragging,
    required this.onSelect,
    required this.onAccept,
  });

  final List<TaskStatusSummary> statuses;
  final int? selectedStatusId;
  final bool dragging;
  final ValueChanged<TaskStatusSummary> onSelect;
  final void Function(BoardTask task, TaskStatusSummary status) onAccept;

  @override
  State<TasksKanbanStatusRail> createState() => TasksKanbanStatusRailState();
}

class TasksKanbanStatusRailState extends State<TasksKanbanStatusRail> {
  static const _edgePx = 72.0;
  static const _scrollStep = 10.0;

  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  int _scrollDirection = 0;
  bool _canScrollUp = false;
  bool _canScrollDown = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateOverflowHints);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateOverflowHints();
    });
  }

  @override
  void didUpdateWidget(covariant TasksKanbanStatusRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statuses.length != widget.statuses.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateOverflowHints();
      });
    }
  }

  @override
  void dispose() {
    stopAutoScroll();
    _scrollController.removeListener(_updateOverflowHints);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateOverflowHints() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final canUp = position.pixels > 2;
    final canDown = position.pixels < position.maxScrollExtent - 2;
    if (canUp == _canScrollUp && canDown == _canScrollDown) return;
    setState(() {
      _canScrollUp = canUp;
      _canScrollDown = canDown;
    });
  }

  void handleDragPointer(Offset globalPosition) {
    if (!_scrollController.hasClients) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final local = box.globalToLocal(globalPosition);
    final nearRail = local.dx >= -100 && local.dx <= box.size.width + 40;
    if (!nearRail) {
      stopAutoScroll();
      return;
    }

    if (local.dy < _edgePx) {
      _startAutoScroll(-1);
    } else if (local.dy > box.size.height - _edgePx) {
      _startAutoScroll(1);
    } else {
      stopAutoScroll();
    }
  }

  void _startAutoScroll(int direction) {
    if (_scrollDirection == direction && _autoScrollTimer != null) return;
    _scrollDirection = direction;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_scrollController.hasClients) return;
      final next = (_scrollController.offset + (_scrollStep * direction)).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      if (next == _scrollController.offset) {
        stopAutoScroll();
        return;
      }
      _scrollController.jumpTo(next);
    });
  }

  void stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _scrollDirection = 0;
  }

  String _label(TaskStatusSummary status, bool isArabic) {
    if (isArabic && status.nameAr.trim().isNotEmpty) {
      return status.nameAr.trim();
    }
    return status.name.trim();
  }

  Color _accent(TaskStatusSummary status) {
    return parseTaskApiColor(
      status.backGroundColor,
      fallback: TaskBoardCard.statusColor(
        TaskDashboardWidgetItem.mapStatus(status.name),
      ),
    );
  }

  Color _labelColor(TaskStatusSummary status) {
    return parseTaskApiColor(status.fontColor, fallback: _accent(status));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      width: 76,
      margin: const EdgeInsets.fromLTRB(0, 8, 8, 8),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: DragTarget<BoardTask>(
        onWillAcceptWithDetails: (_) => false,
        onMove: (details) => handleDragPointer(details.offset),
        onLeave: (_) => stopAutoScroll(),
        builder: (context, _, _) {
          return NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              _updateOverflowHints();
              return false;
            },
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.zero,
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    for (final status in widget.statuses)
                      TasksKanbanStatusDropTarget(
                        label: _label(status, isArabic),
                        count: status.tasksCount,
                        accent: _accent(status),
                        labelColor: _labelColor(status),
                        selected: widget.selectedStatusId == status.id,
                        dragging: widget.dragging,
                        onSelect: () => widget.onSelect(status),
                        onAccept: (task) => widget.onAccept(task, status),
                      ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: TasksKanbanRailOverflowHint(
                    visible: _canScrollUp,
                    up: true,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: TasksKanbanRailOverflowHint(
                    visible: _canScrollDown,
                    up: false,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
