import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_state.dart';

class TasksProjectsCubit extends Cubit<TasksProjectsState> {
  TasksProjectsCubit({required TasksProjectsRepository repository})
    : _repository = repository,
      super(const TasksProjectsState());

  final TasksProjectsRepository _repository;
  final Set<int> _loadedParentIds = {};

  static const _pageSize = 20;

  Future<void> load() async {
    _loadedParentIds.clear();
    await _loadPage(pageNumber: 1);
    if (!state.isSearching) {
      await _ensureRootsLoaded();
    }
  }

  Future<void> refresh() => load();

  /// One-shot lookup fetch for create/edit sheets (no state emit).
  Future<TaskProjectFiltersLookup> fetchFiltersLookup() {
    return _repository.getFiltersLookup();
  }

  /// One-shot project detail; null on failure so UI can keep list row.
  Future<TaskProject?> fetchProject(int id) async {
    try {
      final project = await _repository.getProject(id);
      if (project.id == 0) return null;
      return project;
    } catch (_) {
      return null;
    }
  }

  /// Applies SearchQuery and reloads page 1.
  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed == state.searchQuery) return;

    emit(state.copyWith(searchQuery: trimmed, clearError: true));
    _loadedParentIds.clear();
    await _loadPage(pageNumber: 1);
    if (!state.isSearching) {
      await _ensureRootsLoaded();
    }
  }

  /// Creates a project then reloads the list. Returns false on failure.
  Future<bool> createProject(CreateTaskProjectRequest request) async {
    emit(state.copyWith(clearError: true));

    try {
      await _repository.createProject(request);
      if (isClosed) return false;
      return await _reloadAfterWrite(request.parentProjectId);
    } on ApiException catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: error.message));
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: 'Failed to create project'));
      return false;
    }
  }

  /// Updates a project then reloads the list. Returns false on failure.
  Future<bool> updateProject({
    required int projectId,
    required CreateTaskProjectRequest request,
  }) async {
    emit(state.copyWith(clearError: true));

    try {
      await _repository.updateProject(
        projectId: projectId,
        request: request,
      );
      if (isClosed) return false;
      return await _reloadAfterWrite(request.parentProjectId);
    } on ApiException catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: error.message));
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: 'Failed to update project'));
      return false;
    }
  }

  /// Deletes a project then reloads the list. Returns false on failure.
  Future<bool> deleteProject(TaskProject project) async {
    emit(state.copyWith(clearError: true));

    try {
      await _repository.deleteProject(project.id);
      if (isClosed) return false;

      final parentId = project.parentProjectId ?? 0;
      if (parentId > 0) {
        _loadedParentIds.remove(parentId);
      }
      _loadedParentIds.remove(project.id);

      await refresh();
      if (isClosed) return false;
      if (parentId > 0) {
        await ensureChildrenLoaded(parentId);
      }
      return !isClosed;
    } on ApiException catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: error.message));
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(state.copyWith(errorMessage: 'Failed to delete project'));
      return false;
    }
  }

  Future<bool> _reloadAfterWrite(int parentId) async {
    if (parentId > 0) {
      _loadedParentIds.remove(parentId);
    }

    await refresh();
    if (isClosed) return false;

    if (parentId > 0) {
      await ensureChildrenLoaded(parentId);
    }
    return !isClosed;
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.loadingMore || state.isLoading) return;
    await _loadPage(pageNumber: state.pageNumber + 1, append: true);
  }

  /// Keep paging until at least one root appears or pages end.
  Future<void> _ensureRootsLoaded() async {
    while (!isClosed && state.roots.isEmpty && state.hasNextPage) {
      await _loadPage(pageNumber: state.pageNumber + 1, append: true);
    }
  }

  /// Load subprojects via `ParentId` query (not by paging all roots).
  /// Does not touch [TasksProjectsState.loadingMore] (that flag is list pagination only).
  Future<void> ensureChildrenLoaded(int parentId) async {
    if (_loadedParentIds.contains(parentId)) return;

    try {
      final page = await _repository.getProjects(
        pageNumber: 1,
        pageSize: _pageSize,
        parentId: parentId,
      );
      if (isClosed) return;

      final merged = _mergeChildren(parentId: parentId, children: page.items);
      _loadedParentIds.add(parentId);

      emit(
        state.copyWith(
          status: TasksProjectsStatus.ready,
          items: merged,
          clearError: true,
        ),
      );

      if (page.hasNextPage) {
        await _loadRemainingChildren(parentId, startPage: 2);
      }
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: error.message));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: 'Failed to load subprojects'));
    }
  }

  Future<void> _loadRemainingChildren(
    int parentId, {
    required int startPage,
  }) async {
    var pageNumber = startPage;
    while (!isClosed) {
      final page = await _repository.getProjects(
        pageNumber: pageNumber,
        pageSize: _pageSize,
        parentId: parentId,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          items: _mergeChildren(parentId: parentId, children: page.items),
          loadingMore: false,
        ),
      );
      if (!page.hasNextPage || page.items.isEmpty) return;
      pageNumber += 1;
    }
  }

  List<TaskProject> _mergeChildren({
    required int parentId,
    required List<TaskProject> children,
  }) {
    // Force parent id so children never show up as roots after expand fetch.
    final normalized = [
      for (final child in children)
        TaskProject(
          id: child.id,
          title: child.title,
          description: child.description,
          parentProjectId: parentId,
          subCount: child.subCount,
          startStatusId: child.startStatusId,
          endStatusId: child.endStatusId,
          startStatusName: child.startStatusName,
          endStatusName: child.endStatusName,
          statusesIds: child.statusesIds,
          departmentIds: child.departmentIds,
          userIds: child.userIds,
          subProjects: child.subProjects,
          canAddSub: child.canAddSub,
        ),
    ];
    final childIds = {for (final child in normalized) child.id};
    final kept = state.items.where(
      (project) =>
          project.parentProjectId != parentId && !childIds.contains(project.id),
    );
    return [...kept, ...normalized];
  }

  Future<void> _loadPage({required int pageNumber, bool append = false}) async {
    emit(
      state.copyWith(
        status: append ? state.status : TasksProjectsStatus.loading,
        pageNumber: append ? state.pageNumber : 1,
        hasNextPage: append ? state.hasNextPage : false,
        loadingMore: append,
        clearError: true,
      ),
    );

    try {
      final page = await _repository.getProjects(
        pageNumber: pageNumber,
        pageSize: _pageSize,
        searchQuery: state.searchQuery,
      );
      if (isClosed) return;

      if (append && page.items.isEmpty) {
        emit(state.copyWith(hasNextPage: false, loadingMore: false));
        return;
      }

      emit(
        state.copyWith(
          status: TasksProjectsStatus.ready,
          items: append ? [...state.items, ...page.items] : page.items,
          pageNumber: pageNumber,
          hasNextPage: page.hasNextPage,
          loadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: append ? state.status : TasksProjectsStatus.failure,
          loadingMore: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: append ? state.status : TasksProjectsStatus.failure,
          loadingMore: false,
          errorMessage: append
              ? 'Failed to load more projects'
              : 'Failed to load projects',
        ),
      );
    }
  }
}
