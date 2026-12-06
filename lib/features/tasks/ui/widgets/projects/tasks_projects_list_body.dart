import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_child_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/tasks_projects_empty.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksProjectsListBody extends StatefulWidget {
  const TasksProjectsListBody({
    super.key,
    required this.projects,
    required this.onOpenProject,
  });

  final List<TaskProject> projects;
  final ValueChanged<TaskProject> onOpenProject;

  @override
  State<TasksProjectsListBody> createState() => _TasksProjectsListBodyState();
}

class _TasksProjectsListBodyState extends State<TasksProjectsListBody> {
  final _scrollController = ScrollController();
  final Set<int> _expandedIds = {};
  final Set<int> _loadingIds = {};
  final Map<int, List<TaskProject>> _childrenCache = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;
    context.read<TasksProjectsCubit>().loadMore();
  }

  Future<void> _toggleExpand(TaskProject project) async {
    if (!project.hasSubprojects) return;

    final id = project.id;
    if (_expandedIds.contains(id)) {
      setState(() {
        _expandedIds.remove(id);
        _loadingIds.remove(id);
      });
      return;
    }

    // Insert a dedicated loading row (itemCount changes) so ListView relayouts.
    setState(() {
      _expandedIds.add(id);
      _loadingIds.add(id);
    });

    await context.read<TasksProjectsCubit>().ensureChildrenLoaded(id);
    if (!mounted) return;

    final children = context.read<TasksProjectsCubit>().state.childrenOf(id);
    setState(() {
      _childrenCache[id] = List<TaskProject>.unmodifiable(children);
      _loadingIds.remove(id);
    });
  }

  List<_ProjectListEntry> _visibleEntries(TasksProjectsState state) {
    final entries = <_ProjectListEntry>[];
    for (final root in widget.projects) {
      _appendEntries(entries, root, 0, state);
    }
    return entries;
  }

  void _appendEntries(
    List<_ProjectListEntry> entries,
    TaskProject project,
    int depth,
    TasksProjectsState state,
  ) {
    entries.add(_ProjectListEntry.project(project, depth));
    if (!_expandedIds.contains(project.id)) return;

    if (_loadingIds.contains(project.id)) {
      entries.add(_ProjectListEntry.loading(project.id, depth));
      return;
    }

    final children =
        _childrenCache[project.id] ?? state.childrenOf(project.id);
    for (final child in children) {
      _appendEntries(entries, child, depth + 1, state);
    }
  }

  bool _sameRootIds(List<TaskProject> a, List<TaskProject> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  void _syncChildrenCache(TasksProjectsState state) {
    for (final id in _expandedIds) {
      if (_loadingIds.contains(id)) continue;
      _childrenCache[id] = List<TaskProject>.unmodifiable(
        state.childrenOf(id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<TasksProjectsCubit, TasksProjectsState>(
      listenWhen: (previous, current) => previous.items != current.items,
      listener: (context, state) {
        _syncChildrenCache(state);
        if (mounted) setState(() {});
      },
      buildWhen: (previous, current) {
        if (previous.status != current.status) return true;
        if (previous.loadingMore != current.loadingMore) return true;
        if (previous.errorMessage != current.errorMessage) return true;
        if (previous.searchQuery != current.searchQuery) return true;
        return !_sameRootIds(previous.roots, current.roots);
      },
      builder: (context, state) {
        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError && state.items.isEmpty) {
          return AppPullRefresh(
            refreshing: state.isLoading,
            onRefresh: () => context.read<TasksProjectsCubit>().refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 80),
                Text(
                  state.errorMessage ?? l10n.errorGeneric,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Center(
                  child: FilledButton(
                    onPressed: () => context.read<TasksProjectsCubit>().load(),
                    child: Text(l10n.retry),
                  ),
                ),
              ],
            ),
          );
        }
        if (widget.projects.isEmpty) {
          return AppPullRefresh(
            refreshing: state.isLoading,
            onRefresh: () => context.read<TasksProjectsCubit>().refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 80), TasksProjectsEmpty()],
            ),
          );
        }

        final entries = _visibleEntries(state);
        final showFooter = state.loadingMore;

        return AppPullRefresh(
          refreshing: state.isLoading,
          onRefresh: () => context.read<TasksProjectsCubit>().refresh(),
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
            itemCount: entries.length + (showFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= entries.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }

              final entry = entries[index];
              if (entry.isLoading) {
                return Padding(
                  key: ValueKey<String>('loading-${entry.parentId}'),
                  padding: EdgeInsets.only(
                    left: entry.depth == 0 ? 0 : 12.0 + (entry.depth * 10),
                    bottom: 10,
                  ),
                  child: const SizedBox(
                    height: 44,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                );
              }

              final project = entry.project!;
              final depth = entry.depth;
              final expanded = _expandedIds.contains(project.id);

              final row = depth == 0
                  ? TaskProjectCard(
                      project: project,
                      onOpen: () => widget.onOpenProject(project),
                      isExpanded: expanded,
                      onToggleExpand: project.hasSubprojects
                          ? () => _toggleExpand(project)
                          : null,
                    )
                  : TaskProjectChildRow(
                      project: project,
                      onOpen: () => widget.onOpenProject(project),
                      isExpanded: expanded,
                      onToggleExpand: project.hasSubprojects
                          ? () => _toggleExpand(project)
                          : null,
                    );

              return Padding(
                key: ValueKey<String>('project-${project.id}-$depth'),
                padding: EdgeInsets.only(
                  left: depth == 0 ? 0 : 12.0 + (depth * 10),
                  bottom: 10,
                ),
                child: depth > 0
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: AppColors.secondary.withValues(alpha: 0.4),
                              width: 2,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: row,
                        ),
                      )
                    : row,
              );
            },
          ),
        );
      },
    );
  }
}

class _ProjectListEntry {
  const _ProjectListEntry._({
    required this.depth,
    this.project,
    this.parentId,
    this.isLoading = false,
  });

  factory _ProjectListEntry.project(TaskProject project, int depth) {
    return _ProjectListEntry._(project: project, depth: depth);
  }

  factory _ProjectListEntry.loading(int parentId, int depth) {
    return _ProjectListEntry._(
      parentId: parentId,
      depth: depth,
      isLoading: true,
    );
  }

  final TaskProject? project;
  final int? parentId;
  final int depth;
  final bool isLoading;
}
