part of 'tracker_session_cubit.dart';

const String _shiftMissingMessage = 'Sync today before using the shift.';
const String _masterMissingMessage = 'Sync today before using master data.';

// Shared plumbing: busy/error handling, sync, GPS, cart persistence.

mixin TrackerSessionCore on Cubit<TrackerSessionState> {
  TrackerRepo get _repository;
  TrackerCartStorage get _cartStorage;
  TrackerGpsLocator get _gpsLocator;
  String get _userId;
  String get _userName;
  void _startLocationPings();

  /// Runs [action] with busy/error state. Returns null when it fails.
  Future<T?> _run<T>(Future<T> Function() action) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final result = await action();
      if (!isClosed) emit(state.copyWith(busy: false));
      return result;
    } on TrackerFailure catch (failure) {
      if (isClosed) return null;
      emit(
        state.copyWith(
          busy: false,
          error: failure.message,
          sessionExpired: failure.isUnauthorized,
        ),
      );
      return null;
    }
  }

  void _reportError(String message) {
    if (isClosed) return;
    emit(state.copyWith(error: message));
  }

  Future<void> syncToday() async {
    final master = await _run(_repository.pullToday);
    if (master == null) return;
    final dayLedger = await _run(_repository.pullDayLedger);
    if (isClosed) return;
    emit(
      state.copyWith(
        master: master,
        shift: state.shift ?? _localShift(master),
        ledger: dayLedger == null
            ? state.ledger
            : TrackerDayLedger(
                invoices: dayLedger.invoices,
                collections: dayLedger.collections,
                cheques: dayLedger.cheques,
              ),
      ),
    );
    await _restoreCart();
    _startLocationPings();
  }

  /// Placeholder shift until the server returns a real one on check-in.
  Shift _localShift(MasterData master) {
    return Shift(
      id: 'shift-local',
      userId: _userId,
      startedAt: DateTime.now(),
      attendanceDone: false,
      checklistDone: false,
      loadConfirmed: master.load.confirmed,
      settled: false,
      cashExpected: 0,
      cashDeclared: 0,
      cashInHand: 0,
    );
  }

  Future<GpsFix> currentGps() => _gpsLocator.currentFix();

  /// Live GPS, or the customer's own point when GPS is off/mock (geofence lab).
  Future<GpsFix> demoGpsFor(Customer customer) async {
    final live = await currentGps();
    if (live.locationEnabled && !live.mock) return live;
    return GpsFix(
      lat: customer.lat,
      lng: customer.lng,
      accuracyM: 12,
      mock: false,
      locationEnabled: true,
    );
  }

  Future<void> _replaceCart(Cart cart) async {
    emit(state.copyWith(cart: cart));
    await _cartStorage.save(cart);
  }

  /// Restores the saved draft only when the current cart is empty.
  Future<void> _restoreCart() async {
    if (state.cart.lines.isNotEmpty) return;
    final savedCart = _cartStorage.load();
    if (savedCart == null || isClosed) return;
    emit(state.copyWith(cart: savedCart));
  }
}
