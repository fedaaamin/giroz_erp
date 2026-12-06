import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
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
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_state.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_state.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_tasks_filter_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/global_all_tasks_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/home/project_home_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/board_subtasks_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/change_status_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_pane.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_scope_bar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_app_bar_search_field.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_list_body.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/common/task_bottom_nav.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/tasks_search_sheet.dart';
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
    return _tasks
        .where((task) => task.projectId == selected.id)
        .toList(growable: false);
  }

  List<BoardTask> get _visibleTasks => _filters.apply(_scopedTasks);

  @override
  void initState() {
    super.initState();
    _tab = ModuleDeepLink.consumeTasks().clamp(0, 4);
    _selectedProject = widget.project;
    if (widget.project != null) _tab = 0;
    _tasks = const [];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadProjectsIfNeeded(_tab);
      _loadProjectTasksIfNeeded(_tab);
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
    if (tabIndex != 2 && tabIndex != 3 && tabIndex != 4) return;
    final project = _selectedProject;
    final cubit = context.read<TasksListCubit>();
    if (tabIndex == 4) {
      if (project == null) {
        cubit.loadAllPagesForCalendar();
        return;
      }
      cubit.loadProjectCalendar(project.id);
      return;
    }
    if (tabIndex == 3) {
      if (project == null) {
        cubit.loadAll();
        return;
      }
      cubit.loadProjectBoard(project.id);
      return;
    }
    if (project == null) {
      cubit.loadAll();
      return;
    }
    cubit.load(project.id);
  }

  /// Re-request list + dashboard after create / update / delete.
  Future<void> _reloadAfterMutation() async {
    final futures = <Future<void>>[
      context.read<TasksDashboardCubit>().refresh(),
    ];
    final project = _selectedProject;
    final listCubit = context.read<TasksListCubit>();
    if (_tab == 3 && project != null) {
      futures.add(listCubit.loadProjectBoard(project.id));
    } else if (_tab == 4 && project != null) {
      futures.add(listCubit.loadProjectCalendar(project.id));
    } else if (project != null) {
      if (listCubit.state.projectId == project.id ||
          listCubit.state.filter.projectId == project.id) {
        futures.add(listCubit.reload());
      } else {
        futures.add(listCubit.load(project.id));
      }
    } else if (_tab == 4) {
      futures.add(listCubit.loadAllPagesForCalendar());
    } else if (_tab == 2 || _tab == 3 || listCubit.isGlobalAllMode) {
      futures.add(listCubit.reload());
    }
    if (_tab == 1) {
      futures.add(context.read<TasksProjectsCubit>().refresh());
    }
    await Future.wait(futures);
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

  void _selectProject(TaskProject project) {
    setState(() {
      _selectedProject = project;
      _tab = 0;
    });
  }

  void _clearProjectScope() {
    setState(() => _selectedProject = null);
    context.read<TasksDashboardCubit>().load();
    if (_tab == 4) {
      context.read<TasksListCubit>().loadAllPagesForCalendar();
    } else if (_tab == 2 || _tab == 3) {
      context.read<TasksListCubit>().loadAll();
    } else {
      context.read<TasksListCubit>().clear();
    }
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

  void _setStatusFromSummary(String id, TaskStatusSummary status) {
    final mapped = TaskDashboardWidgetItem.mapStatus(status.name);
    setState(() {
      _tasks = [
        for (final task in _tasks)
          if (task.id == id)
            task.copyWith(
              status: mapped,
              statusId: status.id,
              statusName: status.name,
              statusBackGroundColor: status.backGroundColor,
              statusFontColor: status.fontColor,
            )
          else
            task,
      ];
    });
    context.read<TasksListCubit>().applyLocalStatusSummary(id, status);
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
    await _openDetails(task, startInEditMode: true);
  }

  Future<void> _changeTaskStatus(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final taskId = int.tryParse(task.id);
    if (taskId == null) return;

    final cubit = context.read<TasksListCubit>();
    var statuses = cubit.state.statuses;
    if (statuses.isEmpty) {
      statuses = await cubit.fetchStatuses(
        projectId: task.projectId ?? _selectedProject?.id,
      );
    }
    if (!mounted) return;

    final next = await ChangeStatusSheet.show(
      context,
      statuses: statuses,
      currentStatusId: task.statusId,
    );
    if (next == null || !mounted) return;
    if (next.id == task.statusId) return;

    await _applyStatusChange(
      taskId: taskId,
      taskKey: task.id,
      status: next,
      successMessage: l10n.movedToStatus(next.name),
    );
  }

  Future<void> _applyStatusChange({
    required int taskId,
    required String taskKey,
    required TaskStatusSummary status,
    required String successMessage,
  }) async {
    final cubit = context.read<TasksListCubit>();
    _setStatusFromSummary(taskKey, status);
    try {
      await cubit.updateStatus(taskId: taskId, status: status);
      if (!mounted) return;
      await _reloadAfterMutation();
      if (!mounted) return;
      _snack(successMessage);
    } on ApiException catch (error) {
      if (!mounted) return;
      await _reloadAfterMutation();
      if (!mounted) return;
      _snack(error.message);
    } catch (_) {
      if (!mounted) return;
      await _reloadAfterMutation();
      if (!mounted) return;
      _snack('Failed to update status');
    }
  }

  Future<void> _changeTaskStatusFromSummary(
    String taskKey,
    TaskStatusSummary status,
  ) async {
    final taskId = int.tryParse(taskKey);
    if (taskId == null) return;

    var currentStatusId = 0;
    for (final task in context.read<TasksListCubit>().state.tasks) {
      if (task.id != taskKey) continue;
      currentStatusId = task.statusId;
      break;
    }
    if (currentStatusId == status.id) return;

    await _applyStatusChange(
      taskId: taskId,
      taskKey: taskKey,
      status: status,
      successMessage: AppLocalizations.of(context).movedToStatus(status.name),
    );
  }

  Future<void> _assignUsers(BoardTask task) async {
    final l10n = AppLocalizations.of(context);
    final taskId = int.tryParse(task.id);
    if (taskId == null) return;

    final cubit = context.read<TasksListCubit>();
    await cubit.loadFiltersLookup();
    if (!mounted) return;

    final users = cubit.state.lookup.users;
    var initialIds = List<String>.of(task.assigneeUserIds);
    if (initialIds.isEmpty) {
      final detail = await cubit.fetchTask(taskId);
      if (!mounted) return;
      if (detail != null) {
        initialIds = List<String>.of(detail.assigneeUserIds);
        if (initialIds.isEmpty && detail.assignees.isNotEmpty) {
          initialIds = _assigneeIdsFromNames(detail.assignees, users);
        }
      } else {
        initialIds = _assigneeIdsFromNames(task.assignees, users);
      }
    }

    final result = await AssignUsersSheet.show(
      context,
      initial: initialIds,
      users: users,
    );
    if (result == null || !mounted) return;

    final nameById = {
      for (final user in users)
        if (user.value.trim().isNotEmpty)
          user.value.trim(): user.text.trim().isEmpty
              ? user.value.trim()
              : user.text.trim(),
    };
    final names = [
      for (final id in result)
        if ((nameById[id] ?? '').isNotEmpty) nameById[id]!,
    ];

    try {
      await cubit.updateAssignees(
        taskId: taskId,
        assigneeUserIds: result,
        assigneeNames: names,
      );
      if (!mounted) return;
      _updateTask(
        task.copyWith(assigneeUserIds: result, assignees: names),
      );
      _snack(l10n.assigneesUpdated);
    } on ApiException catch (error) {
      if (!mounted) return;
      _snack(error.message);
    } catch (_) {
      if (!mounted) return;
      _snack('Failed to update assignees');
    }
  }

  List<String> _assigneeIdsFromNames(
    List<String> names,
    List<TaskProjectLookupOption> users,
  ) {
    if (names.isEmpty || users.isEmpty) return const [];
    final idByName = <String, String>{
      for (final user in users)
        if (user.value.trim().isNotEmpty)
          (user.text.trim().isEmpty ? user.value.trim() : user.text.trim())
              .toLowerCase(): user.value.trim(),
    };
    final ids = <String>[];
    for (final name in names) {
      final id = idByName[name.trim().toLowerCase()];
      if (id != null) ids.add(id);
    }
    return ids;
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

    final taskId = int.tryParse(task.id);
    if (taskId == null) {
      _deleteTask(task.id);
      _snack(l10n.taskDeleted);
      return;
    }

    try {
      await context.read<TasksListCubit>().deleteTask(taskId);
      if (!mounted) return;
      _deleteTask(task.id);
      await context.read<TasksDashboardCubit>().refresh();
      if (!mounted) return;
      _snack(l10n.taskDeleted);
    } on ApiException catch (error) {
      if (!mounted) return;
      _snack(error.message);
    } catch (_) {
      if (!mounted) return;
      _snack('Failed to delete task');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openDetails(
    BoardTask task, {
    bool startInEditMode = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await Navigator.of(context).push<TaskDetailsResult>(
      AppPageRoute(
        builder: (_) => TaskDetailsPage(
          taskId: task.id,
          task: task,
          startInEditMode: startInEditMode,
        ),
      ),
    );
    if (!mounted) return;
    await _reloadAfterMutation();
    if (!mounted) return;
    if (result == null) return;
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
    if (_tab == 2 || _tab == 3) {
      await _openAllTasksFilter();
      return;
    }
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

  Future<void> _openAllTasksFilter() async {
    final cubit = context.read<TasksListCubit>();
    await cubit.loadFiltersLookup();
    if (!mounted) return;
    final state = cubit.state;
    final result = await showAllTasksFilterSheet(
      context: context,
      filter: state.filter,
      lookup: state.lookup,
    );
    if (result == null || !mounted) return;
    await cubit.applyFilter(result);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    _snack(result.hasSearchCriteria ? l10n.filter : l10n.searchCleared);
  }

  Future<void> _openSubtasks(BoardTask task) async {
    await BoardSubtasksDialog.show(context, task);
  }

  Future<TaskProject> _projectWithStatuses(TaskProject project) async {
    if (project.statusesIds.isNotEmpty) return project;
    final fresh = await context
        .read<TasksProjectsCubit>()
        .fetchProject(project.id);
    if (fresh == null || !mounted) return project;
    setState(() => _selectedProject = fresh);
    return fresh;
  }

  Future<void> _addTask() async {
    final selected = _selectedProject;
    if (selected != null) {
      final project = await _projectWithStatuses(selected);
      if (!mounted) return;
      final cubit = context.read<TasksListCubit>();
      await cubit.loadFiltersLookup();
      if (!mounted) return;
      final request = await CreateTaskDialog.showForProject(
        context,
        projectId: project.id,
        lookup: cubit.state.lookup,
        projectStatusIds: project.statusesIds,
        defaultStatusId: project.startStatusId,
      );
      if (request == null || !mounted) return;
      try {
        await cubit.createTask(request);
        if (!mounted) return;
        await context.read<TasksDashboardCubit>().refresh();
        if (!mounted) return;
        _snack(AppLocalizations.of(context).createTask);
      } on ApiException catch (error) {
        if (!mounted) return;
        _snack(error.message);
      } catch (_) {
        if (!mounted) return;
        _snack('Failed to create task');
      }
      return;
    }

    _snack(AppLocalizations.of(context).projects);
  }

  Future<void> _openCreateProject() async {
    final created = await showCreateProjectSheet(context: context);
    if (created != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).projectCreated)),
    );
  }

  Widget _fabButton({
    required VoidCallback onPressed,
    String? tooltip,
    EdgeInsetsGeometry padding = const EdgeInsets.only(bottom: 8),
  }) {
    return Padding(
      padding: padding,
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
    if ((_tab == 2 || _tab == 3) &&
        _selectedProject != null &&
        canCreateProject) {
      return _fabButton(
        onPressed: _addTask,
        // Clear status rail on kanban (rail ~76 + margin).
        padding: _tab == 3
            ? const EdgeInsets.only(bottom: 8, right: 64)
            : const EdgeInsets.only(bottom: 8),
      );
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
            BlocBuilder<TasksListCubit, TasksListState>(
              buildWhen: (previous, next) =>
                  previous.filter.hasSearchCriteria !=
                  next.filter.hasSearchCriteria,
              builder: (context, listState) {
                return BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
                  buildWhen: (previous, next) =>
                      previous.searchQuery != next.searchQuery,
                  builder: (context, projectsState) {
                    final projectsSearchActive =
                        _tab == 1 &&
                        (_projectsSearchOpen ||
                            projectsState.searchQuery.trim().isNotEmpty);
                    final listFilterActive =
                        (_tab == 2 || _tab == 3) &&
                        listState.filter.hasSearchCriteria;
                    return HrModuleAppBar(
                      onHome:
                          widget.onHome ??
                          () => Navigator.of(context).maybePop(),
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
                          : (listFilterActive ||
                                (_tab != 2 &&
                                    _tab != 3 &&
                                    _filters.isEmpty == false)),
                      onAvatar: () {
                        Navigator.of(context).push(
                          AppPageRoute<void>(
                            builder: (_) => const ProfilePage(),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
            BlocBuilder<TasksListCubit, TasksListState>(
              buildWhen: (previous, next) =>
                  previous.isLoading != next.isLoading ||
                  previous.isLoadingMore != next.isLoadingMore,
              builder: (context, listState) {
                return BlocBuilder<TasksProjectsCubit, TasksProjectsState>(
                  buildWhen: (previous, next) =>
                      previous.isLoading != next.isLoading,
                  builder: (context, projectsState) {
                    return BlocBuilder<
                      TasksDashboardCubit,
                      TasksDashboardState
                    >(
                      buildWhen: (previous, next) =>
                          previous.isLoading != next.isLoading,
                      builder: (context, dashboardState) {
                        final showLine = switch (_tab) {
                          0 => dashboardState.isLoading,
                          1 => projectsState.isLoading,
                          2 || 3 || 4 =>
                            listState.isLoading && !listState.isLoadingMore,
                          _ => false,
                        };
                        if (!showLine) {
                          return const SizedBox.shrink();
                        }
                        return const LinearProgressIndicator(minHeight: 2);
                      },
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
                          onOpenProject: _selectProject,
                        );
                      },
                    ),
                    3 => BlocBuilder<TasksListCubit, TasksListState>(
                      buildWhen: (previous, next) =>
                          previous.status != next.status ||
                          previous.tasks != next.tasks ||
                          previous.statuses != next.statuses ||
                          previous.hasNextPage != next.hasNextPage ||
                          previous.isLoadingMore != next.isLoadingMore ||
                          previous.errorMessage != next.errorMessage,
                      builder: (context, listState) {
                        final showLoader =
                            listState.status == TasksListStatus.initial ||
                            (listState.isLoading &&
                                listState.tasks.isEmpty &&
                                !listState.hasError);
                        if (showLoader) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final boardTasks = _filters.apply(listState.tasks);
                        return TaskBoardPane(
                          tasks: boardTasks,
                          statuses: listState.statuses,
                          draggingId: _draggingId,
                          onOpenDetails: _openDetails,
                          onOpenSubtasks: _openSubtasks,
                          onDragStarted: (task) =>
                              setState(() => _draggingId = task.id),
                          onDragEnded: () =>
                              setState(() => _draggingId = null),
                          onStatusAccept: _changeTaskStatusFromSummary,
                          refreshing:
                              listState.isLoading && !listState.isLoadingMore,
                          loadingMore: listState.isLoadingMore,
                          hasMore: listState.hasNextPage,
                          onRefresh: _reloadAfterMutation,
                          onLoadMore: () =>
                              context.read<TasksListCubit>().loadMore(),
                        );
                      },
                    ),
                    4 => BlocBuilder<TasksListCubit, TasksListState>(
                      buildWhen: (previous, next) =>
                          previous.status != next.status ||
                          previous.tasks != next.tasks ||
                          previous.hasNextPage != next.hasNextPage ||
                          previous.isLoadingMore != next.isLoadingMore ||
                          previous.errorMessage != next.errorMessage,
                      builder: (context, listState) {
                        final showLoader =
                            listState.status == TasksListStatus.initial ||
                            (listState.isLoading &&
                                listState.tasks.isEmpty &&
                                !listState.hasError);
                        if (showLoader) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return CalendarScreen(
                          tasks: listState.tasks,
                          onAdd: _addTask,
                          onOpenTask: _openDetails,
                          refreshing:
                              listState.isLoading && !listState.isLoadingMore,
                          onRefresh: _reloadAfterMutation,
                        );
                      },
                    ),
                    _ => GlobalAllTasksBody(
                      filters: _filters,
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
