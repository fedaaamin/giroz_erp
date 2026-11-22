import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_state.dart';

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
    await _ensureRootsLoaded();
  }

  Future<void> refresh() => load();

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
  Future<void> ensureChildrenLoaded(int parentId) async {
    if (_loadedParentIds.contains(parentId)) return;

    emit(state.copyWith(loadingMore: true, clearError: true));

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
          loadingMore: false,
          clearError: true,
        ),
      );

      if (page.hasNextPage) {
        await _loadRemainingChildren(parentId, startPage: 2);
      }
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(loadingMore: false, errorMessage: error.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'Failed to load subprojects',
        ),
      );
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
    final withoutParentKids = state.items
        .where((project) => project.parentProjectId != parentId)
        .toList();
    return [...withoutParentKids, ...children];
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
