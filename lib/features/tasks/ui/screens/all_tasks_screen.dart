import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/all_task_list_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/status_filter_chip.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum TaskQuickAction { edit, changeStatus, assignUsers, delete }

/// Filtered list view — horizontal status chips + compact task rows.
class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({
    super.key,
    required this.tasks,
    this.onAdd,
    this.onEdit,
    this.onChangeStatus,
    this.onAssignUsers,
    this.onDelete,
    this.onOpenTask,
  });

  final List<BoardTask> tasks;
  final VoidCallback? onAdd;
  final ValueChanged<BoardTask>? onEdit;
  final ValueChanged<BoardTask>? onChangeStatus;
  final ValueChanged<BoardTask>? onAssignUsers;
  final ValueChanged<BoardTask>? onDelete;
  final Future<void> Function(BoardTask task)? onOpenTask;

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  static const _primary = AppColors.secondary;

  /// null = All Tasks
  TaskBoardStatus? _filter;

  int _count(TaskBoardStatus? status) {
    if (status == null) return widget.tasks.length;
    return widget.tasks.where((t) => t.status == status).length;
  }

  List<BoardTask> get _visible {
    if (_filter == null) return widget.tasks;
    return widget.tasks.where((t) => t.status == _filter).toList();
  }

  String _sectionTitle(AppLocalizations l10n) {
    if (_filter == null) return l10n.allTasks;
    return TaskBoardCard.statusLabel(_filter!, context);
  }

  IconData get _sectionIcon {
    if (_filter == null) return Icons.radio_button_checked;
    return TaskBoardCard.statusIcon(_filter!);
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

    final filters = <(TaskBoardStatus?, String)>[
      (null, l10n.allTasks),
      (TaskBoardStatus.inProgress, l10n.inProgress),
      (TaskBoardStatus.pending, l10n.pending),
      (TaskBoardStatus.todo, l10n.statusTodo),
      (TaskBoardStatus.complete, l10n.statusComplete),
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Padding(
            //   padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            //   child: Text(
            //     l10n.filterByStatus,
            //     style: TextStyle(
            //       fontSize: 11,
            //       fontWeight: FontWeight.w700,
            //       letterSpacing: 0.8,
            //       color: isDark
            //           ? Colors.white54
            //           : AppColors.onSurfaceVariant.withValues(alpha: 0.75),
            //     ),
            //   ),
            // ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final status = filters[i].$1;
                  final label = filters[i].$2;
                  final selected = _filter == status;
                  final count = _count(status);
                  return StatusFilterChip(
                    label: label,
                    count: count,
                    selected: selected,
                    onTap: () => setState(() => _filter = status),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16),
            //   child: Row(
            //     children: [
            //       Icon(
            //         _sectionIcon,
            //         size: 20,
            //         color: _filter == null
            //             ? _primary
            //             : TaskBoardCard.statusColor(_filter!),
            //       ),
            //       const SizedBox(width: 8),
            //       // Expanded(
            //       //   child: Text(
            //       //     _sectionTitle(l10n),
            //       //     style: TextStyle(
            //       //       fontSize: 17,
            //       //       fontWeight: FontWeight.w800,
            //       //       color: isDark ? Colors.white : AppColors.onSurface,
            //       //     ),
            //       //   ),
            //       // ),
            //       Text(
            //         l10n.tasksCount(visible.length),
            //         style: TextStyle(
            //           fontSize: 13,
            //           fontWeight: FontWeight.w600,
            //           color: isDark
            //               ? Colors.white54
            //               : AppColors.onSurfaceVariant,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            const SizedBox(height: 12),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noTasks,
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.4),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.separated(
                      key: ValueKey(_filter),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        widget.onAdd != null ? 88 : 24,
                      ),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final task = visible[i];
                        return AllTaskListCard(
                          task: task,
                          onTap: () => _openDetails(task),
                          onQuickAction: (action) =>
                              _onQuickAction(task, action),
                        );
                      },
                    ),
            ),
          ],
        ),
        if (widget.onAdd != null)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: null,
              onPressed: widget.onAdd,
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded),
            ),
          ),
      ],
    );
  }
}
