import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_state.dart';

/// Tasks and journey for one salesman (supervisor assigns, salesman completes).
class TrackerTasksCubit extends Cubit<TrackerTasksState> {
  TrackerTasksCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerTasksState());

  final TrackerRepo _repository;
  StreamSubscription<List<AssignedTask>>? _tasksSubscription;

  /// Loads the user's tasks and journey, then keeps tasks live.
  Future<void> load(String userId) async {
    emit(state.copyWith(status: TrackerLoadStatus.loading, clearError: true));
    try {
      final tasks = await _repository.assignedTasks(userId);
      final journey = await _repository.journeyForUser(userId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TrackerLoadStatus.success,
          tasks: tasks,
          journey: journey,
        ),
      );
      _watchTasks(userId);
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  Future<AssignedTask?> assignTask({
    required String userId,
    required String title,
    VisitTaskKind kind = VisitTaskKind.check,
    String createdByName = '',
    String? areaId,
    String? areaName,
    String? customerId,
    String? customerName,
    double? lat,
    double? lng,
    List<TaskChecklistItem> checklist = const [],
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueAt,
    bool addToJourney = true,
    bool fromItinerary = false,
  }) {
    return _runBusy(
      () => _repository.assignTask(
        userId: userId,
        title: title,
        kind: kind,
        createdByName: createdByName,
        areaId: areaId,
        areaName: areaName,
        customerId: customerId,
        customerName: customerName,
        lat: lat,
        lng: lng,
        checklist: checklist,
        priority: priority,
        dueAt: dueAt,
        addToJourney: addToJourney,
        fromItinerary: fromItinerary,
      ),
      onSuccess: (created) =>
          emit(state.copyWith(tasks: _withTaskFirst(created))),
    );
  }

  Future<AssignedTask?> completeTask(String id) {
    return _runBusy(
      () => _repository.completeAssignedTask(id),
      onSuccess: (done) => emit(state.copyWith(tasks: _replaceById(done))),
    );
  }

  Future<List<JourneyStop>?> setJourney({
    required String userId,
    required List<String> customerIds,
    List<List<TaskChecklistItem>> checklists = const [],
    String createdByName = '',
  }) {
    return _runBusy(
      () => _repository.setJourneyForUser(
        userId: userId,
        customerIds: customerIds,
        checklists: checklists,
        createdByName: createdByName,
      ),
      onSuccess: (journey) => emit(state.copyWith(journey: journey)),
    );
  }

  /// Runs a write call with busy flag. Returns null when it fails.
  Future<T?> _runBusy<T>(
    Future<T> Function() action, {
    required void Function(T result) onSuccess,
  }) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final result = await action();
      if (isClosed) return result;
      onSuccess(result);
      emit(state.copyWith(busy: false));
      return result;
    } on TrackerFailure catch (failure) {
      if (isClosed) return null;
      emit(state.copyWith(busy: false, errorMessage: failure.message));
      return null;
    }
  }

  List<AssignedTask> _replaceById(AssignedTask updated) {
    return [
      for (final task in state.tasks) task.id == updated.id ? updated : task,
    ];
  }

  /// Prefers [created] at front; drops same id if watch stream already added it.
  List<AssignedTask> _withTaskFirst(AssignedTask created) {
    return [
      created,
      for (final task in state.tasks)
        if (task.id != created.id) task,
    ];
  }

  void _watchTasks(String userId) {
    _tasksSubscription?.cancel();
    _tasksSubscription = _repository
        .watchAssignedTasks(userId)
        .listen(
          (tasks) => emit(state.copyWith(tasks: tasks)),
          onError: (Object error) {
            if (error is TrackerFailure) _emitFailure(error);
          },
        );
  }

  void _emitFailure(TrackerFailure failure) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TrackerLoadStatus.failure,
        errorMessage: failure.message,
      ),
    );
  }

  @override
  Future<void> close() {
    _tasksSubscription?.cancel();
    return super.close();
  }
}
