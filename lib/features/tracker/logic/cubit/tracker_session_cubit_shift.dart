// ignore_for_file: curly_braces_in_flow_control_structures

part of 'tracker_session_cubit.dart';

// Attendance, vehicle checklist, van load, cashier and settlement.

mixin TrackerSessionShift on Cubit<TrackerSessionState>, TrackerSessionCore {
  Future<void> stampAttendance() async {
    final shift = state.shift;
    if (shift == null) return _reportError(_shiftMissingMessage);
    final gps = await currentGps();
    final checkedIn = await _run(
      () => _repository.attendanceCheckIn(shiftId: shift.id, gps: gps),
    );
    if (checkedIn == null) return;
    emit(state.copyWith(shift: checkedIn));
    await completeChecklist();
  }

  Future<void> completeChecklist() async {
    final shift = state.shift;
    if (shift == null) return _reportError(_shiftMissingMessage);
    final updated = await _run(() => _repository.completeChecklist(shift.id));
    if (updated == null) return;
    emit(state.copyWith(shift: updated));
  }

  Future<void> confirmLoad(List<LoadLine> lines) async {
    final master = state.master;
    final shift = state.shift;
    if (master == null || shift == null)
      return _reportError(_masterMissingMessage);
    final load = await _run(
      () => _repository.confirmLoad(loadId: master.load.id, lines: lines),
    );
    if (load == null) return;
    emit(
      state.copyWith(
        master: master.copyWith(load: load, stock: _stockFromConfirmed(lines)),
        shift: shift.copyWith(loadConfirmed: true),
      ),
    );
  }

  List<VanStockLine> _stockFromConfirmed(List<LoadLine> lines) {
    return [
      for (final line in lines)
        VanStockLine(
          productId: line.productId,
          qtySaleable: line.qtyConfirmed,
          qtyQuarantine: 0,
        ),
    ];
  }

  Future<Shift?> confirmCashier() async {
    final shift = state.shift;
    if (shift == null) {
      _reportError(_shiftMissingMessage);
      return null;
    }
    final updated = await _run(() => _repository.confirmCashier(shift.id));
    if (updated != null) emit(state.copyWith(shift: updated));
    return updated;
  }

  Future<Shift?> settle({
    required double cashDeclared,
    required List<StockCountLine> counts,
    required List<String> handedChequeIds,
  }) async {
    final shift = state.shift;
    if (shift == null) {
      _reportError(_shiftMissingMessage);
      return null;
    }
    final updated = await _run(
      () => _repository.settleShift(
        shiftId: shift.id,
        cashDeclared: cashDeclared,
        counts: counts,
        handedChequeIds: handedChequeIds,
      ),
    );
    if (updated == null) return null;
    emit(
      state.copyWith(
        shift: updated,
        ledger: state.ledger.withChequesHanded(handedChequeIds),
      ),
    );
    return updated;
  }
}
