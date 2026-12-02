import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_state.dart';

/// Notification list for one audience (supervisor or salesman).
class TrackerNotificationsCubit extends Cubit<TrackerNotificationsState> {
  TrackerNotificationsCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerNotificationsState());

  final TrackerRepo _repository;
  StreamSubscription<List<AppNotification>>? _subscription;

  /// Loads the list for [role], then keeps it live.
  Future<void> load(TrackerFieldRole role) async {
    final audience = role == TrackerFieldRole.supervisor
        ? 'supervisor'
        : 'salesman';
    emit(
      state.copyWith(
        status: TrackerLoadStatus.loading,
        audience: audience,
        clearError: true,
      ),
    );
    try {
      final notifications = await _repository.notificationsFor(audience);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TrackerLoadStatus.success,
          notifications: notifications,
        ),
      );
      _watch(audience);
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  Future<void> markAllRead() async {
    if (state.audience.isEmpty) return;
    try {
      await _repository.markNotificationsRead(state.audience);
      if (isClosed) return;
      emit(state.copyWith(notifications: _allMarkedRead()));
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  List<AppNotification> _allMarkedRead() {
    return [for (final item in state.notifications) item.copyWith(read: true)];
  }

  void _watch(String audience) {
    _subscription?.cancel();
    _subscription = _repository
        .watchNotifications(audience)
        .listen(
          (notifications) => emit(state.copyWith(notifications: notifications)),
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
    _subscription?.cancel();
    return super.close();
  }
}
