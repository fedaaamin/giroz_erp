import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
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
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_dashboard_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_list_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/list/project_scoped_all_tasks_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/board_subtasks_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/change_status_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/edit_task_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/seed_board_tasks.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/status_tasks_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/management/task_board_pane.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_scope_bar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_app_bar_search_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_list_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_bottom_nav.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/tasks_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskManagementPage extends StatelessWidget {
  const TaskManagementPage({super.key, this.onHome, this.project});

  final VoidCallback? onHome;
  final TaskProject? project;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TasksProjectsCubit>()),
        BlocProvider(create: (_) => sl<TasksDashboardCubit>()..load()),
        BlocProvider(create: (_) => sl<TasksListCubit>()),
      ],
      child: _TaskManagementBody(onHome: onHome, project: project),
    );
  }
}

class _TaskManagementBody extends StatefulWidget {
  const _TaskManagementBody({this.onHome, this.project});

  final VoidCallback? onHome;
  final TaskProject? project;

  @override
  State<_TaskManagementBody> createState() => _TaskManagementBodyState();
}

class _TaskManagementBodyState extends State<_TaskManagementBody> {
  late int _tab;
  String? _draggingId;
  TasksSearchFilters _filters = TasksSearchFilters.empty;
  TaskProject? _selectedProject;
  bool _projectsSearchOpen = false;
  final _projectsSearchController = TextEditingController();
  final _projectsSearchFocusNode = FocusNode();
  Timer? _projectsSearchDebounce;

  late List<BoardTask> _tasks;

  List<BoardTask> get _scopedTasks {
    final selected = _selectedProject;
    if (selected == null) return _tasks;
    final matched = _tasks
        .where((task) => task.projectId == selected.id)
        .toList(growable: false);
    // Demo bridge: real API ids rarely match seed ids — keep board usable.
    if (matched.isEmpty) return _tasks;
    return matched;
  }

  List<BoardTask> get _visibleTasks => _filters.apply(_scopedTasks);

  @override
  void initState() {
    super.initState();
    _tab = ModuleDeepLink.consumeTasks().clamp(0, 4);
    _selectedProject = widget.project;
    if (widget.project != null) _tab = 0;
    _tasks = List.of(seedBoardTasks);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadProjectsIfNeeded(_tab);
      if (ModuleDeepLink.consumeTaskCreate()) _addTask();
    });
  }

  @override
  void dispose() {
    _projectsSearchDebounce?.cancel();
    _projectsSearchController.dispose();
    _projectsSearchFocusNode.dispose();
    super.dispose();
  }

  void _setTab(int index) {
    if (_tab == index) return;
    if (_tab == 1 && index != 1) {
      _closeProjectsSearch(clearQuery: true);
    }
    setState(() => _tab = index);
    _loadProjectsIfNeeded(index);
    _loadProjectTasksIfNeeded(index);
  }

  void _loadProjectsIfNeeded(int tabIndex) {
    if (tabIndex != 1) return;
    final cubit = context.read<TasksProjectsCubit>();
    if (cubit.state.status != TasksProjectsStatus.initial) return;
    cubit.load();
  }

  void _loadProjectTasksIfNeeded(int tabIndex) {
    final project = _selectedProject;
    if (tabIndex != 2 || project == null) return;
    context.read<TasksListCubit>().load(project.id);
  }

  void _toggleProjectsSearch() {
    if (_projectsSearchOpen) {
      _closeProjectsSearch(clearQuery: true);
      return;
    }
    setState(() => _projectsSearchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _projectsSearchFocusNode.requestFocus();
    });
  }

  void _closeProjectsSearch({required bool clearQuery}) {
    _projectsSearchDebounce?.cancel();
    setState(() => _projectsSearchOpen = false);
    if (!clearQuery) return;
    if (_projectsSearchController.text.isNotEmpty) {
      _projectsSearchController.clear();
    }
    context.read<TasksProjectsCubit>().search('');
  }

  void _onProjectsSearchChanged(String value) {
    _projectsSearchDebounce?.cancel();
    _projectsSearchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<TasksProjectsCubit>().search(value);
    });
  }

  void _clearProjectsSearchField() {
    _projectsSearchController.clear();
    _projectsSearchDebounce?.cancel();
    context.read<TasksProjectsCubit>().search('');
  }

  int _count(TaskBoardStatus status) =>
      _visibleTasks.where((task) => task.status == status).length;

  void _selectProject(TaskProject project) {
    setState(() {
      _selectedProject = project;
      _tab = 0;
    });
  }

  void _clearProjectScope() {
    setState(() => _selectedProject = null);
    context.read<TasksListCubit>().clear();
    context.read<TasksDashboardCubit>().load();
  }

  void _onProjectDeleted() {
    setState(() {
      _selectedProject = null;
      _tab = 1;
    });
    context.read<TasksListCubit>().clear();
    context.read<TasksDashboardCubit>().load();
    _loadProjectsIfNeeded(1);
  }

  void _openProject(TaskProject project) {
    _selectProject(project);
  }

  void _setStatus(String id, TaskBoardStatus status) {
    setState(() {
      _tasks = [
        for (final task in _tasks)
          if (task.id == id) task.copyWith(status: status) else task,
      ];
    });
  }

  void _updateTask(BoardTask task) {
    setState(() {
      _tasks = [
        for (final item in _tasks)
          if (item.id == task.id) task else item,
      ];
    });
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks = _tasks.where((task) => task.id != id).toList(growable: false);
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
    final next = await ChangeStatusSheet.show(context, current: task.status);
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
    final items = _visibleTasks.where((task) => task.status == status).toList();
    await StatusTasksSheet.show(context, status: status, items: items);
  }

  Future<void> _openSubtasks(BoardTask task) async {
    await BoardSubtasksDialog.show(context, task);
  }

  Future<void> _addTask() async {
    final created = await CreateTaskDialog.show(context);
    if (created == null || !mounted) return;
    final scoped = created.copyWith(projectId: _selectedProject?.id);
    setState(() => _tasks = [scoped, ..._tasks]);
  }

  Future<void> _openCreateProject() async {
    final created = await showCreateProjectSheet(context: context);
    if (created != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).projectCreated)),
    );
  }

  Widget _fabButton({required VoidCallback onPressed, String? tooltip}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FloatingActionButton(
        heroTag: null,
        tooltip: tooltip,
        onPressed: onPressed,
        backgroundColor: AppColors.secondaryBright,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget? _buildFloatingActionButton(bool canCreateProject) {
    if (_tab == 1 && canCreateProject) {
      return _fabButton(
        onPressed: _openCreateProject,
        tooltip: AppLocalizations.of(context).createProject,
      );
    }
    if (_tab == 3 && canCreateProject) {
      return _fabButton(onPressed: _addTask);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canCreateProject = context.watch<ClaimsCubit>().allows(
      GirozClaim.taskmanagementprojectcreate,
    );

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
              buildWhen: (previous, next) =>
                  previous.searchQuery != next.searchQuery,
              builder: (context, projectsState) {
                final projectsSearchActive =
                    _tab == 1 &&
                    (_projectsSearchOpen ||
                        projectsState.searchQuery.trim().isNotEmpty);
                return HrModuleAppBar(
                  onHome:
                      widget.onHome ?? () => Navigator.of(context).maybePop(),
                  center: _tab == 1 && _projectsSearchOpen
                      ? TasksProjectsAppBarSearchField(
                          controller: _projectsSearchController,
                          focusNode: _projectsSearchFocusNode,
                          hintText: l10n.search,
                          onChanged: _onProjectsSearchChanged,
                          onClear: _clearProjectsSearchField,
                        )
                      : TaskScopeBar(
                          projectTitle: _selectedProject?.title,
                          fallbackTitle: l10n.allTasks,
                          onClear: _selectedProject == null
                              ? null
                              : _clearProjectScope,
                        ),
                  onSearch: _tab == 1 ? _toggleProjectsSearch : _openSearch,
                  searchActive: _tab == 1
                      ? projectsSearchActive
                      : _filters.isEmpty == false,
                  onAvatar: () {
                    Navigator.of(context).push(
                      AppPageRoute<void>(builder: (_) => const ProfilePage()),
                    );
                  },
                );
              },
            ),
            Expanded(
              child: AppTabSwitcher(
                child: KeyedSubtree(
                  key: ValueKey<int>(_tab),
                  child: switch (_tab) {
                    0 =>
                      _selectedProject == null
                          ? DashboardScreen(
                              tasks: _visibleTasks,
                              onOpenTask: _openDetails,
                              useApiWidgets: true,
                            )
                          : ProjectHomeBody(
                              projectId: _selectedProject!.id,
                              onOpenSubproject: _selectProject,
                              onProjectDeleted: _onProjectDeleted,
                              onProjectUpdated: _selectProject,
                            ),
                    1 => BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
                      builder: (context, state) {
                        return TasksProjectsListBody(
                          projects: state.visibleProjects,
                          onOpenProject: _openProject,
                        );
                      },
                    ),
                    3 => TaskBoardPane(
                      tasks: _visibleTasks,
                      todoCount: _count(TaskBoardStatus.todo),
                      progressCount: _count(TaskBoardStatus.inProgress),
                      pendingCount: _count(TaskBoardStatus.pending),
                      doneCount: _count(TaskBoardStatus.complete),
                      draggingId: _draggingId,
                      onOpenDetails: _openDetails,
                      onOpenSubtasks: _openSubtasks,
                      onDragStarted: (task) =>
                          setState(() => _draggingId = task.id),
                      onDragEnded: () => setState(() => _draggingId = null),
                      onStatusTap: _openStatusSheet,
                      onStatusAccept: _setStatus,
                    ),
                    4 => CalendarScreen(
                      tasks: _visibleTasks,
                      onAdd: _addTask,
                      onOpenTask: _openDetails,
                    ),
                    _ => _selectedProject == null
                        ? AllTasksScreen(
                            tasks: _visibleTasks,
                            onAdd: _addTask,
                            onEdit: _editTask,
                            onChangeStatus: _changeTaskStatus,
                            onAssignUsers: _assignUsers,
                            onDelete: _confirmDeleteTask,
                            onOpenTask: _openDetails,
                          )
                        : ProjectScopedAllTasksBody(
                            filters: _filters,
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
        floatingActionButton: _buildFloatingActionButton(canCreateProject),
        bottomNavigationBar: TaskBottomNav(
          index: _tab,
          projectScoped: _selectedProject != null,
          onChanged: _setTab,
        ),
      ),
    );
  }
}
