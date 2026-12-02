import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_day_ledger.dart';

/// Salesman day state: master data, shift, draft cart and open visit.
class TrackerSessionState extends Equatable {
  const TrackerSessionState({
    this.master,
    this.shift,
    this.cart = const Cart(),
    this.activeVisit,
    this.busy = false,
    this.error,
    this.sortNearest = false,
    this.sessionExpired = false,
    this.ledger = const TrackerDayLedger(),
  });

  final MasterData? master;
  final Shift? shift;
  final Cart cart;
  final Visit? activeVisit;
  final bool busy;
  final String? error;
  final bool sortNearest;

  /// True when the backend answered 401. UI should log the user out.
  final bool sessionExpired;

  /// Documents posted today (safe, settlement and collection screens).
  final TrackerDayLedger ledger;

  bool get dayStarted => shift != null && shift!.dayReady;
  DateTime? get lastSynced => master?.syncedAt;

  TrackerSessionState copyWith({
    MasterData? master,
    Shift? shift,
    Cart? cart,
    Visit? activeVisit,
    bool? busy,
    String? error,
    bool? sortNearest,
    bool? sessionExpired,
    TrackerDayLedger? ledger,
    bool clearVisit = false,
    bool clearError = false,
  }) {
    return TrackerSessionState(
      master: master ?? this.master,
      shift: shift ?? this.shift,
      cart: cart ?? this.cart,
      activeVisit: clearVisit ? null : (activeVisit ?? this.activeVisit),
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
      sortNearest: sortNearest ?? this.sortNearest,
      sessionExpired: sessionExpired ?? this.sessionExpired,
      ledger: ledger ?? this.ledger,
    );
  }

  @override
  List<Object?> get props => [
    master,
    shift,
    cart,
    activeVisit,
    busy,
    error,
    sortNearest,
    sessionExpired,
    ledger,
  ];
}
