import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';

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
  });

  final List<BoardTask> tasks;
  final VoidCallback? onAdd;
  final ValueChanged<BoardTask>? onEdit;
  final ValueChanged<BoardTask>? onChangeStatus;
  final ValueChanged<BoardTask>? onAssignUsers;
  final ValueChanged<BoardTask>? onDelete;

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

  String _statusLabel(TaskBoardStatus status, bool isAr) {
    return switch (status) {
      TaskBoardStatus.todo => isAr ? 'للقيام' : 'To Do',
      TaskBoardStatus.inProgress => isAr ? 'قيد التنفيذ' : 'In Progress',
      TaskBoardStatus.pending => isAr ? 'معلق' : 'Pending',
      TaskBoardStatus.complete => isAr ? 'مكتمل' : 'Complete',
    };
  }

  String _sectionTitle(bool isAr) {
    if (_filter == null) return isAr ? 'كل المهام' : 'All Tasks';
    return _statusLabel(_filter!, isAr);
  }

  IconData get _sectionIcon {
    if (_filter == null) return Icons.radio_button_checked;
    return TaskBoardCard.statusIcon(_filter!);
  }

  void _openDetails(BoardTask task) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final visible = _visible;

    final filters = <(TaskBoardStatus?, String)>[
      (null, isAr ? 'كل المهام' : 'All Tasks'),
      (TaskBoardStatus.inProgress, isAr ? 'قيد التنفيذ' : 'In Progress'),
      (TaskBoardStatus.pending, isAr ? 'معلق' : 'Pending'),
      (TaskBoardStatus.todo, isAr ? 'للقيام' : 'To Do'),
      (TaskBoardStatus.complete, isAr ? 'مكتمل' : 'Complete'),
    ];

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                isAr ? 'تصفية حسب الحالة' : 'FILTER BY STATUS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: isDark
                      ? Colors.white54
                      : AppColors.onSurfaceVariant.withValues(alpha: 0.75),
                ),
              ),
            ),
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
                  return _StatusFilterChip(
                    label: label,
                    count: count,
                    selected: selected,
                    onTap: () => setState(() => _filter = status),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    _sectionIcon,
                    size: 20,
                    color: _filter == null
                        ? _primary
                        : TaskBoardCard.statusColor(_filter!),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sectionTitle(isAr),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    isAr ? '${visible.length} مهام' : '${visible.length} tasks',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.white54
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(
                        isAr ? 'لا توجد مهام' : 'No tasks',
                        style: TextStyle(
                          color: Colors.black.withValues(alpha: 0.4),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.separated(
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
                        return _AllTaskListCard(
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

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  static const _primary = AppColors.secondary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? _primary : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? scheme.onPrimary : AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.surfaceContainerLowest
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: selected ? _primary : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllTaskListCard extends StatelessWidget {
  const _AllTaskListCard({
    required this.task,
    required this.onTap,
    required this.onQuickAction,
  });

  final BoardTask task;
  final VoidCallback onTap;
  final ValueChanged<TaskQuickAction> onQuickAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final urgent = task.priority == 'Urgent' || task.priority == 'High';

    return Material(
      color: isDark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 4, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, left: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: isDark
                              ? Colors.white60
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: isDark
                                ? Colors.white54
                                : AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            task.dueDate,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white54
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (urgent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E6),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isAr ? 'عاجل' : 'Urgent',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF9F1239),
                            ),
                          ),
                        ),
                      PopupMenuButton<TaskQuickAction>(
                        tooltip: isAr ? 'إجراءات سريعة' : 'Quick actions',
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.more_vert,
                          color: isDark
                              ? Colors.white70
                              : AppColors.onSurfaceVariant,
                        ),
                        onSelected: onQuickAction,
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: TaskQuickAction.edit,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.edit_outlined),
                              title: Text(isAr ? 'تعديل المهمة' : 'Edit Task'),
                            ),
                          ),
                          PopupMenuItem(
                            value: TaskQuickAction.changeStatus,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.swap_horiz_rounded),
                              title: Text(isAr ? 'تغيير الحالة' : 'Change Status'),
                            ),
                          ),
                          PopupMenuItem(
                            value: TaskQuickAction.assignUsers,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.person_add_alt_1_outlined),
                              title: Text(isAr ? 'تعيين المستخدمين' : 'Assign Users'),
                            ),
                          ),
                          PopupMenuItem(
                            value: TaskQuickAction.delete,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                              title: Text(
                                isAr ? 'حذف المهمة' : 'Delete Task',
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 44,
                    height: 28,
                    child: Stack(
                      children: [
                        for (var i = 0;
                            i < task.assignees.take(2).length;
                            i++)
                          Positioned(
                            left: i * 16.0,
                            child: _MiniAvatar(task.assignees[i]),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) {
    final isFirst = letter.toUpperCase().startsWith('A') ||
        letter.toUpperCase() == 'AR';
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFirst ? const Color(0xFF6063EE) : const Color(0xFFFD56A7),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        letter.length > 2 ? letter.substring(0, 2) : letter,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
