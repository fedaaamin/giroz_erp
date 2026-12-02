import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_state.dart';
import 'package:giroz_erp/features/tracker/logic/itinerary_stop_draft.dart';

/// Builds and saves the itinerary (ordered stops + per-stop tasks) of one salesman.
class TrackerItineraryCubit extends Cubit<TrackerItineraryState> {
  TrackerItineraryCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerItineraryState());

  final TrackerRepo _repository;

  /// Picks a salesman and loads the stops the supervisor saved before.
  Future<void> selectRep(String userId, List<Customer> customers) async {
    emit(TrackerItineraryState(userId: userId, loadingStops: true));
    try {
      final journey = await _repository.journeyForUser(userId);
      final tasks = await _repository.assignedTasks(userId);
      if (isClosed) return;
      final stops = _draftsFrom(journey, tasks);
      emit(
        TrackerItineraryState(
          userId: userId,
          stops: stops,
          areaIds: _areaIdsOf(stops, customers),
        ),
      );
    } on TrackerFailure catch (failure) {
      if (isClosed) return;
      emit(
        TrackerItineraryState(userId: userId, errorMessage: failure.message),
      );
    }
  }

  void setAreas(Set<String> areaIds) {
    emit(state.copyWith(areaIds: areaIds));
  }

  /// Adds a stop. Returns false when the customer is already on the route.
  bool addStop(Customer customer) {
    if (state.hasStop(customer.id)) return false;
    emit(
      state.copyWith(
        stops: [
          ...state.stops,
          ItineraryStopDraft(customerId: customer.id),
        ],
        areaIds: customer.areaId.isEmpty
            ? state.areaIds
            : {...state.areaIds, customer.areaId},
      ),
    );
    return true;
  }

  void removeStop(int index) {
    if (!_isValidIndex(index)) return;
    final stops = [...state.stops]..removeAt(index);
    emit(state.copyWith(stops: stops));
  }

  void moveStop(int index, int delta) {
    final target = index + delta;
    if (!_isValidIndex(index) || !_isValidIndex(target)) return;
    final stops = [...state.stops];
    final moved = stops.removeAt(index);
    stops.insert(target, moved);
    emit(state.copyWith(stops: stops));
  }

  void addChecklistItem(int stopIndex, TaskChecklistItem item) {
    _replaceChecklist(stopIndex, (items) => [...items, item]);
  }

  void removeChecklistItem(int stopIndex, int itemIndex) {
    _replaceChecklist(stopIndex, (items) => [...items]..removeAt(itemIndex));
  }

  /// Saves the route, then creates one visit task per stop. Returns true on success.
  Future<bool> save({
    required List<Customer> customers,
    required String createdByName,
    required bool isAr,
    required String Function(String customerName) visitTitleFor,
  }) async {
    final userId = state.userId;
    if (userId == null) return false;
    emit(state.copyWith(saving: true, clearError: true));
    try {
      await _saveJourney(userId, createdByName);
      await _createStopTasks(
        userId: userId,
        customers: customers,
        createdByName: createdByName,
        isAr: isAr,
        visitTitleFor: visitTitleFor,
      );
      if (isClosed) return true;
      emit(state.copyWith(saving: false));
      return true;
    } on TrackerFailure catch (failure) {
      if (isClosed) return false;
      emit(state.copyWith(saving: false, errorMessage: failure.message));
      return false;
    }
  }

  Future<void> _saveJourney(String userId, String createdByName) {
    return _repository.setJourneyForUser(
      userId: userId,
      customerIds: [for (final stop in state.stops) stop.customerId],
      checklists: [for (final stop in state.stops) stop.checklist],
      createdByName: createdByName,
    );
  }

  Future<void> _createStopTasks({
    required String userId,
    required List<Customer> customers,
    required String createdByName,
    required bool isAr,
    required String Function(String customerName) visitTitleFor,
  }) async {
    for (final stop in state.stops) {
      final customer = customers
          .where((item) => item.id == stop.customerId)
          .firstOrNull;
      final customerName = customer?.label(isAr) ?? stop.customerId;
      await _repository.assignTask(
        userId: userId,
        title: visitTitleFor(customerName),
        kind: stop.checklist.isNotEmpty
            ? stop.checklist.first.kind
            : VisitTaskKind.check,
        createdByName: createdByName,
        areaId: _areaIdFor(customer),
        areaName: customer?.areaLabel(isAr),
        customerId: stop.customerId,
        customerName: customerName,
        lat: customer?.lat,
        lng: customer?.lng,
        checklist: stop.checklist,
        addToJourney: false,
        fromItinerary: true,
      );
    }
  }

  String? _areaIdFor(Customer? customer) {
    if (customer != null && customer.areaId.isNotEmpty) return customer.areaId;
    return state.areaIds.isEmpty ? null : state.areaIds.first;
  }

  /// Journey stops come first; open itinerary tasks fill in missing checklists.
  List<ItineraryStopDraft> _draftsFrom(
    List<JourneyStop> journey,
    List<AssignedTask> tasks,
  ) {
    return [
      for (final stop in journey)
        ItineraryStopDraft(
          customerId: stop.customerId,
          checklist: stop.checklist.isNotEmpty
              ? stop.checklist
              : _checklistFromTasks(tasks, stop.customerId),
        ),
    ];
  }

  List<TaskChecklistItem> _checklistFromTasks(
    List<AssignedTask> tasks,
    String customerId,
  ) {
    final match = tasks
        .where(
          (task) =>
              !task.done && task.fromItinerary && task.customerId == customerId,
        )
        .firstOrNull;
    return match?.checklist ?? const [];
  }

  Set<String> _areaIdsOf(
    List<ItineraryStopDraft> stops,
    List<Customer> customers,
  ) {
    final areaIds = <String>{};
    for (final stop in stops) {
      final customer = customers
          .where((item) => item.id == stop.customerId)
          .firstOrNull;
      if (customer != null && customer.areaId.isNotEmpty) {
        areaIds.add(customer.areaId);
      }
    }
    return areaIds;
  }

  void _replaceChecklist(
    int stopIndex,
    List<TaskChecklistItem> Function(List<TaskChecklistItem> items) update,
  ) {
    if (!_isValidIndex(stopIndex)) return;
    final stops = [...state.stops];
    final stop = stops[stopIndex];
    stops[stopIndex] = stop.copyWith(checklist: update(stop.checklist));
    emit(state.copyWith(stops: stops));
  }

  bool _isValidIndex(int index) => index >= 0 && index < state.stops.length;
}
