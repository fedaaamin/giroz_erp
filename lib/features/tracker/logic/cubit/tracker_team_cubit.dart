import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_state.dart';

/// Supervisor view: live rep positions and today's team KPIs.
class TrackerTeamCubit extends Cubit<TrackerTeamState> {
  TrackerTeamCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerTeamState());

  final TrackerRepo _repository;
  StreamSubscription<List<RepPosition>>? _positionsSubscription;

  /// Loads positions and KPIs, then keeps positions live.
  Future<void> load() async {
    emit(state.copyWith(status: TrackerLoadStatus.loading, clearError: true));
    try {
      final positions = await _repository.teamPositions();
      final kpis = await _repository.teamKpis();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TrackerLoadStatus.success,
          positions: positions,
          kpis: kpis,
        ),
      );
      _watchPositions();
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  Future<void> refreshKpis() async {
    try {
      final kpis = await _repository.teamKpis();
      if (isClosed) return;
      emit(state.copyWith(kpis: kpis));
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  /// Remotely ends a salesman's tracker session.
  Future<bool> forceLogoutUser(String userId) async {
    try {
      await _repository.forceLogoutUser(userId);
      if (isClosed) return true;
      await refreshKpis();
      return true;
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
      return false;
    }
  }

  void _watchPositions() {
    _positionsSubscription?.cancel();
    _positionsSubscription = _repository.watchTeamPositions().listen(
      (positions) => emit(state.copyWith(positions: positions)),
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
    _positionsSubscription?.cancel();
    return super.close();
  }
}
