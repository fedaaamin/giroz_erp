import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:giroz_erp/features/dashboard/domain/module_deep_link.dart';
import 'package:giroz_erp/features/dashboard/presentation/pages/dashboard_screen.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_bottom_nav.dart';

class TaskManagementPage extends StatefulWidget {
  const TaskManagementPage({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends State<TaskManagementPage> {
  late int _tab;
  String? _draggingId;

  late List<BoardTask> _tasks;

  @override
  void initState() {
    super.initState();
    _tab = ModuleDeepLink.consumeTasks().clamp(0, 3);
    _tasks = List.of(_seedTasks);
    if (ModuleDeepLink.consumeTaskCreate()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addTask();
      });
    }
  }

  int _count(TaskBoardStatus s) =>
      _tasks.where((t) => t.status == s).length;

  void _setStatus(String id, TaskBoardStatus status) {
    setState(() {
      _tasks = [
        for (final t in _tasks)
          if (t.id == id) t.copyWith(status: status) else t,
      ];
    });
  }

  void _updateTask(BoardTask task) {
    setState(() {
      _tasks = [
        for (final t in _tasks)
          if (t.id == task.id) task else t,
      ];
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks = _tasks.where((t) => t.id != id).toList(growable: false);
    });
  }

  Future<void> _editTask(BoardTask task) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final title = TextEditingController(text: task.title);
    final desc = TextEditingController(text: task.description);
    final updated = await showModalBottomSheet<BoardTask>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Material(
            color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isAr ? 'تعديل المهمة' : 'Edit Task',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: title,
                    decoration: InputDecoration(
                      labelText: isAr ? 'العنوان' : 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: desc,
                    decoration: InputDecoration(
                      labelText: isAr ? 'الوصف' : 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final t = title.text.trim();
                        if (t.isEmpty) return;
                        Navigator.pop(
                          ctx,
                          task.copyWith(
                            title: t,
                            description: desc.text.trim().isEmpty
                                ? task.description
                                : desc.text.trim(),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                      ),
                      child: Text(isAr ? 'حفظ' : 'Save'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      title.dispose();
      desc.dispose();
    });
    if (updated == null || !mounted) return;
    _updateTask(updated);
    _snack(isAr ? 'تم تحديث المهمة' : 'Task updated');
  }

  Future<void> _changeTaskStatus(BoardTask task) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final next = await showModalBottomSheet<TaskBoardStatus>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final statuses = TaskBoardStatus.values;
        return Material(
          color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isAr ? 'تغيير الحالة' : 'Change Status',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final status in statuses)
                    ListTile(
                      leading: Icon(
                        TaskBoardCard.statusIcon(status),
                        color: TaskBoardCard.statusColor(status),
                      ),
                      title: Text(TaskBoardCard.statusLabel(status)),
                      trailing: task.status == status
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.secondary)
                          : null,
                      onTap: () => Navigator.pop(ctx, status),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (next == null || !mounted) return;
    _setStatus(task.id, next);
    _snack(
      isAr
          ? 'تم النقل إلى ${TaskBoardCard.statusLabel(next)}'
          : 'Moved to ${TaskBoardCard.statusLabel(next)}',
    );
  }

  Future<void> _assignUsers(BoardTask task) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    const pool = ['A', 'Y', 'SJ', 'MC', 'AR', 'DM'];
    var selected = Set<String>.from(task.assignees);
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Material(
              color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isAr ? 'تعيين المستخدمين' : 'Assign Users',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final user in pool)
                            FilterChip(
                              label: Text(user),
                              selected: selected.contains(user),
                              onSelected: (v) {
                                setModal(() {
                                  if (v) {
                                    selected.add(user);
                                  } else {
                                    selected.remove(user);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            Navigator.pop(ctx, selected.toList(growable: false)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: Text(isAr ? 'حفظ' : 'Save'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (result == null || !mounted) return;
    _updateTask(task.copyWith(assignees: result));
    _snack(isAr ? 'تم تحديث المعيّنين' : 'Assignees updated');
  }

  Future<void> _confirmDeleteTask(BoardTask task) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAr ? 'حذف المهمة' : 'Delete Task'),
        content: Text(
          isAr
              ? 'حذف "${task.title}"؟ لا يمكن التراجع.'
              : 'Delete "${task.title}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(isAr ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _deleteTask(task.id);
    _snack(isAr ? 'تم حذف المهمة' : 'Task deleted');
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openSearch() async {
    final ctrl = TextEditingController();
    final q = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Material(
            color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Search tasks…',
                      prefixIcon: Icon(Icons.search_rounded),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) => Navigator.pop(ctx, v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, ctrl.text),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                    ),
                    child: const Text('Search'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    // Sheet still animating — dispose after route tear-down.
    Future<void>.delayed(const Duration(milliseconds: 350), ctrl.dispose);
    if (q == null || !mounted) return;
    _snack(q.trim().isEmpty ? 'Cleared' : 'Search: $q');
  }

  Future<void> _openStatusSheet(TaskBoardStatus status) async {
    final items = _tasks.where((t) => t.status == status).toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final color = TaskBoardCard.statusColor(status);
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Material(
              color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${TaskBoardCard.statusLabel(status)} Tasks',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${items.length} tasks',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(
                            child: Text(
                              'No tasks found',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.black38,
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: controller,
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) {
                              final t = items[i];
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF4FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.black12,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            t.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          t.priority ?? 'Medium',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: t.priority == 'Urgent'
                                                ? AppColors.danger
                                                : AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      t.description,
                                      style: const TextStyle(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openSubtasks(BoardTask task) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final list = task.subtasks.isNotEmpty
            ? task.subtasks
            : const [
                TaskSubItem(
                  title: 'Task item placeholder',
                  description: 'No sub-tasks defined for this task.',
                ),
              ];
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${task.title} Sub-tasks',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final st = list[i];
                      final color = TaskBoardCard.statusColor(st.status);
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border(
                            left: BorderSide(color: color, width: 4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    st.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  TaskBoardCard.statusLabel(st.status),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              st.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  st.date,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                const Spacer(),
                                Text(
                                  '${st.priority} Priority',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: st.priority == 'Urgent' ||
                                            st.priority == 'High'
                                        ? AppColors.danger
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addTask() async {
    final title = TextEditingController();
    final desc = TextEditingController();
    final created = await showModalBottomSheet<BoardTask>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Material(
            color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'New Task',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: desc,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final t = title.text.trim();
                        if (t.isEmpty) return;
                        Navigator.pop(
                          ctx,
                          BoardTask(
                            id: 'pt${DateTime.now().millisecondsSinceEpoch}',
                            title: t,
                            description: desc.text.trim().isEmpty
                                ? 'New task'
                                : desc.text.trim(),
                            status: TaskBoardStatus.todo,
                            dueDate: 'Tomorrow',
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                      ),
                      child: const Text('Add'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      title.dispose();
      desc.dispose();
    });
    if (created == null || !mounted) return;
    setState(() => _tasks = [created, ..._tasks]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            HrModuleAppBar(
              onHome: widget.onHome ?? () => Navigator.of(context).maybePop(),
              title: 'Task Management',
              onSearch: _openSearch,
              onAvatar: () {
                Navigator.of(context).push(
                  AppPageRoute<void>(builder: (_) => const ProfilePage()),
                );
              },
            ),
            Expanded(
              child: switch (_tab) {
                1 => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLowest
                                  .withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: scheme.outlineVariant
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _tasks.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) {
                                final t = _tasks[i];
                                return TaskBoardCard(
                                  task: t,
                                  compact: false,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      AppPageRoute<void>(
                                        builder: (_) => TaskDetailsPage(
                                          taskId: t.id,
                                          task: t,
                                        ),
                                      ),
                                    );
                                  },
                                  onSubtasks: () => _openSubtasks(t),
                                  onDragStarted: () =>
                                      setState(() => _draggingId = t.id),
                                  onDragEnded: () =>
                                      setState(() => _draggingId = null),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _StatusSidebar(
                          todo: _count(TaskBoardStatus.todo),
                          progress: _count(TaskBoardStatus.inProgress),
                          pending: _count(TaskBoardStatus.pending),
                          done: _count(TaskBoardStatus.complete),
                          draggingId: _draggingId,
                          onTap: _openStatusSheet,
                          onAccept: _setStatus,
                        ),
                      ],
                    ),
                  ),
                2 => CalendarScreen(
                    tasks: _tasks,
                    onAdd: _addTask,
                  ),
                3 => DashboardScreen(tasks: _tasks),
                _ => AllTasksScreen(
                    tasks: _tasks,
                    onAdd: _addTask,
                    onEdit: _editTask,
                    onChangeStatus: _changeTaskStatus,
                    onAssignUsers: _assignUsers,
                    onDelete: _confirmDeleteTask,
                  ),
              },
            ),
          ],
        ),
        floatingActionButton: _tab == 1
            ? Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: _addTask,
                  backgroundColor: AppColors.secondaryBright,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.add_rounded, size: 28),
                ),
              )
            : null,
        bottomNavigationBar: TaskBottomNav(
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
      ),
    );
  }
}

class _StatusSidebar extends StatelessWidget {
  const _StatusSidebar({
    required this.todo,
    required this.progress,
    required this.pending,
    required this.done,
    required this.onTap,
    required this.onAccept,
    this.draggingId,
  });

  final int todo;
  final int progress;
  final int pending;
  final int done;
  final String? draggingId;
  final ValueChanged<TaskBoardStatus> onTap;
  final void Function(String id, TaskBoardStatus status) onAccept;

  @override
  Widget build(BuildContext context) {
    final items = [
      (TaskBoardStatus.todo, 'TODO', todo),
      (TaskBoardStatus.inProgress, 'PROGRESS', progress),
      (TaskBoardStatus.pending, 'PENDING', pending),
      (TaskBoardStatus.complete, 'DONE', done),
    ];

    return Container(
      width: 56,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerLowest
            .withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _StatusStrip(
                status: items[i].$1,
                label: items[i].$2,
                count: items[i].$3,
                showBorder: i < items.length - 1,
                onTap: () => onTap(items[i].$1),
                onAccept: (id) => onAccept(id, items[i].$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.status,
    required this.label,
    required this.count,
    required this.showBorder,
    required this.onTap,
    required this.onAccept,
  });

  final TaskBoardStatus status;
  final String label;
  final int count;
  final bool showBorder;
  final VoidCallback onTap;
  final ValueChanged<String> onAccept;

  @override
  Widget build(BuildContext context) {
    final color = TaskBoardCard.statusColor(status);

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onAccept(d.data),
      builder: (context, candidate, _) {
        final over = candidate.isNotEmpty;
        return Material(
          color: color.withValues(alpha: over ? 0.28 : 0.1),
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: showBorder
                    ? Border(
                        bottom: BorderSide(
                          color: Colors.black.withValues(alpha: 0.06),
                        ),
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  Center(
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: over ? FontWeight.w900 : FontWeight.w800,
                          letterSpacing: over ? 1.2 : 0.6,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 6,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
            .colorScheme
            .surfaceContainerLowest
            .withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final _seedTasks = <BoardTask>[
  BoardTask(
    id: 'pt1',
    title: 'UI Implementation',
    description:
        'Setting up the project repository and main screen user interfaces.',
    status: TaskBoardStatus.inProgress,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    priority: 'Urgent',
    assignees: const ['AR', 'ML'],
    subtasks: const [
      TaskSubItem(
        title: 'Define folder structure',
        description: 'Create src, assets, and components folders.',
        priority: 'High',
      ),
      TaskSubItem(
        title: 'Initialize Git',
        description: 'Set up .gitignore and first commit.',
        status: TaskBoardStatus.complete,
      ),
      TaskSubItem(
        title: 'Setup CI/CD',
        description: 'Configure GitHub Actions workflow.',
        priority: 'Urgent',
      ),
    ],
  ),
  BoardTask(
    id: 'pt2',
    title: 'Task 2',
    description: 'Designing initial wireframes.',
    status: TaskBoardStatus.todo,
    dueDate: '08-06-2026',
    dueAt: DateTime(2026, 6, 8),
    progress: 30,
    subtasks: const [
      TaskSubItem(
        title: 'User Flow Mapping',
        description: 'Sketch out navigation paths.',
        status: TaskBoardStatus.complete,
      ),
      TaskSubItem(
        title: 'Low-fi Wireframes',
        description: 'Create grayscale mockups.',
        status: TaskBoardStatus.inProgress,
        priority: 'High',
      ),
      TaskSubItem(
        title: 'Feedback round 1',
        description: 'Present to product owner.',
      ),
      TaskSubItem(
        title: 'Moodboard creation',
        description: 'Inspiration for UI visuals.',
        priority: 'Low',
      ),
      TaskSubItem(
        title: 'Style guide draft',
        description: 'Colors, typography and grid.',
      ),
    ],
  ),
  BoardTask(
    id: 'pt3',
    title: 'Task 3',
    description: 'User research interviews.',
    status: TaskBoardStatus.todo,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [
      TaskSubItem(
        title: 'Recruit participants',
        description: 'Email potential interviewees.',
        date: '09-06-2026',
      ),
      TaskSubItem(
        title: 'Draft script',
        description: 'Prepare interview questions.',
        priority: 'High',
        date: '09-06-2026',
      ),
    ],
  ),
  BoardTask(
    id: 'pt4',
    title: 'Task 4',
    description: 'Competitor analysis.',
    status: TaskBoardStatus.todo,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
      TaskSubItem(title: 'S4', description: 'd'),
    ],
  ),
  BoardTask(
    id: 'pt5',
    title: 'Task 5',
    description: 'Information architecture.',
    status: TaskBoardStatus.pending,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [TaskSubItem(title: 'S1', description: 'a')],
  ),
  // June 6 — many tasks for +N indicator
  for (var i = 0; i < 9; i++)
    BoardTask(
      id: 'j6-$i',
      title: 'Sprint item ${i + 1}',
      description: 'Queued work for June 6.',
      status: i % 3 == 0
          ? TaskBoardStatus.todo
          : i % 3 == 1
              ? TaskBoardStatus.inProgress
              : TaskBoardStatus.pending,
      dueDate: '06-06-2026',
      dueAt: DateTime(2026, 6, 6),
    ),
  const BoardTask(
    id: 'pt6',
    title: 'Task 6',
    description: 'Updating continuous documentation...',
    status: TaskBoardStatus.pending,
    dueDate: 'Tomorrow',
    dueAt: null,
  ),
  BoardTask(
    id: 'pt7',
    title: 'Task 7',
    description: 'Finishing UI components...',
    status: TaskBoardStatus.inProgress,
    dueDate: '10-06-2026',
    dueAt: DateTime(2026, 6, 10),
    progress: 65,
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
      TaskSubItem(title: 'S4', description: 'd'),
      TaskSubItem(title: 'S5', description: 'e'),
      TaskSubItem(title: 'S6', description: 'f'),
    ],
  ),
  BoardTask(
    id: 'pt8',
    title: 'Task 8',
    description: 'Client feedback session.',
    status: TaskBoardStatus.todo,
    dueDate: '11-06-2026',
    dueAt: DateTime(2026, 6, 11),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
    ],
  ),
  BoardTask(
    id: 'pt9',
    title: 'Task 9',
    description: 'Accessibility audit.',
    status: TaskBoardStatus.todo,
    dueDate: '12-06-2026',
    dueAt: DateTime(2026, 6, 12),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
    ],
  ),
  BoardTask(
    id: 'pt10',
    title: 'Task 10',
    description: 'Final prototype review.',
    status: TaskBoardStatus.todo,
    dueDate: '12-06-2026',
    dueAt: DateTime(2026, 6, 12),
    subtasks: const [TaskSubItem(title: 'S1', description: 'a')],
  ),
  // June 20 — another busy day
  for (var i = 0; i < 9; i++)
    BoardTask(
      id: 'j20-$i',
      title: 'Release item ${i + 1}',
      description: 'Queued work for June 20.',
      status: i.isEven ? TaskBoardStatus.todo : TaskBoardStatus.complete,
      dueDate: '20-06-2026',
      dueAt: DateTime(2026, 6, 20),
    ),
];
