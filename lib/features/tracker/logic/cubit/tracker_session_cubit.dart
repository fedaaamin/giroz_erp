import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_state.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_cart_editor.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_day_ledger.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_cart_storage.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_gps_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

part 'tracker_session_cubit_core.dart';
part 'tracker_session_cubit_shift.dart';
part 'tracker_session_cubit_visit.dart';
part 'tracker_session_cubit_cart.dart';
part 'tracker_session_cubit_documents.dart';

/// Salesman day facade. Feature methods live in `part` mixins.
///
/// Call [bindUser] when the tracker hub opens; the cubit never reads AuthCubit.
class TrackerSessionCubit extends Cubit<TrackerSessionState>
    with
        TrackerSessionCore,
        TrackerSessionShift,
        TrackerSessionVisit,
        TrackerSessionCart,
        TrackerSessionDocuments {
  TrackerSessionCubit({
    required TrackerRepo repository,
    required SharedPreferences preferences,
    TrackerGpsLocator gpsLocator = const TrackerGpsLocator(),
  }) : _repository = repository,
       _cartStorage = TrackerCartStorage(preferences),
       _gpsLocator = gpsLocator,
       super(const TrackerSessionState());

  static const Duration _pingInterval = Duration(seconds: 12);

  @override
  final TrackerRepo _repository;

  @override
  final TrackerCartStorage _cartStorage;

  @override
  final TrackerGpsLocator _gpsLocator;

  @override
  String _userId = '';

  @override
  String _userName = '';

  TrackerFieldRole _role = TrackerFieldRole.salesman;
  Timer? _pingTimer;

  /// Sets who is using the tracker. Salesmen start sending location pings.
  void bindUser({
    required String userId,
    required TrackerFieldRole role,
    String userName = '',
  }) {
    _userId = userId;
    _userName = userName;
    _role = role;
    if (state.master != null) _startLocationPings();
  }

  /// Clears the whole session (logout or user switch).
  Future<void> reset() async {
    _pingTimer?.cancel();
    await _cartStorage.clear();
    if (isClosed) return;
    emit(const TrackerSessionState());
  }

  void setSortNearest(bool value) {
    emit(state.copyWith(sortNearest: value));
  }

  void toggleSort() => setSortNearest(!state.sortNearest);

  String newIdempotencyKey() => const Uuid().v4();

  @override
  void _startLocationPings() {
    _pingTimer?.cancel();
    if (_role != TrackerFieldRole.salesman) return;
    _pingTimer = Timer.periodic(_pingInterval, (_) => _sendLocationPing());
  }

  Future<void> _sendLocationPing() async {
    if (_userId.isEmpty) return;
    try {
      final gps = await currentGps();
      await _repository.pingLocation(_buildPing(gps));
    } on TrackerFailure catch (failure) {
      _handlePingFailure(failure);
    }
  }

  LocationPing _buildPing(GpsFix gps) {
    return LocationPing(
      userId: _userId,
      lat: gps.lat,
      lng: gps.lng,
      at: DateTime.now(),
      status: state.activeVisit != null
          ? RepStatus.visiting
          : RepStatus.traveling,
      accuracyM: gps.accuracyM,
    );
  }

  void _handlePingFailure(TrackerFailure failure) {
    if (!failure.isUnauthorized || isClosed) {
      debugPrint('Tracker location ping failed: ${failure.message}');
      return;
    }
    emit(state.copyWith(error: failure.message, sessionExpired: true));
  }

  @override
  Future<void> close() {
    _pingTimer?.cancel();
    return super.close();
  }
}
