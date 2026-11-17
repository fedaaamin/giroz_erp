import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/calendar/ui/screens/calendar_screen.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/dashboard/ui/screens/dashboard_screen.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/board_subtasks_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/change_status_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/edit_task_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/seed_board_tasks.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/status_tasks_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/task_board_pane.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_bottom_nav.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/tasks_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskManagementPage extends StatefulWidget {
  const TaskManagementPage({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends State<TaskManagementPage> {
  late int _tab;
  String? _draggingId;
  TasksSearchFilters _filters = TasksSearchFilters.empty;

  late List<BoardTask> _tasks;

  List<BoardTask> get _visibleTasks => _filters.apply(_tasks);

  @override
  void initState() {
    super.initState();
    _tab = ModuleDeepLink.consumeTasks().clamp(0, 3);
    _tasks = List.of(seedBoardTasks);
    if (ModuleDeepLink.consumeTaskCreate()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addTask();
      });
    }
  }

  int _count(TaskBoardStatus s) =>
      _visibleTasks.where((t) => t.status == s).length;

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
    final l10n = AppLocalizations.of(context);
    final updated = await EditTaskSheet.show(context, task);
    if (updated == null || !mounted) return;
    _updateTask(updated);
    _snack(l10n.taskUpdated);
  }

  Future<void> _changeTaskStatus(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final next = await ChangeStatusSheet.show(
      context,
      current: task.status,
    );
    if (next == null || !mounted) return;
    _setStatus(task.id, next);
    _snack(l10n.movedToStatus(TaskBoardCard.statusLabel(next, context)));
  }

  Future<void> _assignUsers(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final result = await AssignUsersSheet.show(
      context,
      initial: task.assignees,
    );
    if (result == null || !mounted) return;
    _updateTask(task.copyWith(assignees: result));
    _snack(l10n.assigneesUpdated);
  }

  Future<void> _confirmDeleteTask(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTask),
        content: Text(l10n.deleteTaskConfirm(task.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _deleteTask(task.id);
    _snack(l10n.taskDeleted);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openDetails(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final result = await Navigator.of(context).push<TaskDetailsResult>(
      AppPageRoute(
        builder: (_) => TaskDetailsPage(taskId: task.id, task: task),
      ),
    );
    if (result == null || !mounted) return;
    switch (result.action) {
      case TaskDetailsAction.saved:
        if (result.task != null) {
          _updateTask(result.task!);
          _snack(l10n.changesSaved);
        }
      case TaskDetailsAction.deleted:
        _deleteTask(task.id);
        _snack(l10n.taskDeleted);
      case TaskDetailsAction.duplicated:
        if (result.task != null) {
          setState(() => _tasks = [result.task!, ..._tasks]);
          _snack(l10n.taskDuplicated);
        }
      case TaskDetailsAction.archived:
        _deleteTask(task.id);
        _snack(l10n.archived);
    }
  }

  Future<void> _openSearch() async {
    final l10n = AppLocalizations.of(context);
    final result = await showTasksSearchSheet(
      context: context,
      initial: _filters,
    );
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    _snack(
      result.isEmpty
          ? l10n.searchCleared
          : (result.query.isEmpty
              ? l10n.filter
              : l10n.searchQuery(result.query)),
    );
  }

  Future<void> _openStatusSheet(TaskBoardStatus status) async {
    final items = _visibleTasks.where((t) => t.status == status).toList();
    await StatusTasksSheet.show(context, status: status, items: items);
  }

  Future<void> _openSubtasks(BoardTask task) async {
    await BoardSubtasksDialog.show(context, task);
  }

  Future<void> _addTask() async {
    final created = await CreateTaskDialog.show(context);
    if (created == null || !mounted) return;
    setState(() => _tasks = [created, ..._tasks]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            HrModuleAppBar(
              onHome: widget.onHome ?? () => Navigator.of(context).maybePop(),
              title: l10n.taskManagement,
              onSearch: _openSearch,
              onAvatar: () {
                Navigator.of(context).push(
                  AppPageRoute<void>(builder: (_) => const ProfilePage()),
                );
              },
            ),
            Expanded(
              child: AppTabSwitcher(
                child: KeyedSubtree(
                  key: ValueKey<int>(_tab),
                  child: switch (_tab) {
                    0 => DashboardScreen(
                        tasks: _visibleTasks,
                        onOpenTask: _openDetails,
                      ),
                    2 => TaskBoardPane(
                        tasks: _visibleTasks,
                        todoCount: _count(TaskBoardStatus.todo),
                        progressCount: _count(TaskBoardStatus.inProgress),
                        pendingCount: _count(TaskBoardStatus.pending),
                        doneCount: _count(TaskBoardStatus.complete),
                        draggingId: _draggingId,
                        onOpenDetails: _openDetails,
                        onOpenSubtasks: _openSubtasks,
                        onDragStarted: (t) =>
                            setState(() => _draggingId = t.id),
                        onDragEnded: () =>
                            setState(() => _draggingId = null),
                        onStatusTap: _openStatusSheet,
                        onStatusAccept: _setStatus,
                      ),
                    3 => CalendarScreen(
                        tasks: _visibleTasks,
                        onAdd: _addTask,
                        onOpenTask: _openDetails,
                      ),
                    _ => AllTasksScreen(
                        tasks: _visibleTasks,
                        onAdd: _addTask,
                        onEdit: _editTask,
                        onChangeStatus: _changeTaskStatus,
                        onAssignUsers: _assignUsers,
                        onDelete: _confirmDeleteTask,
                        onOpenTask: _openDetails,
                      ),
                  },
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: _tab == 2 &&
                context.watch<ClaimsCubit>().allows(
                      GirozClaim.taskmanagementprojectcreate,
                    )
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
