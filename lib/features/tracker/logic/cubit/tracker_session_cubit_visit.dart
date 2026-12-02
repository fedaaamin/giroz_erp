part of 'tracker_session_cubit.dart';

// Customer visits: check-in, tasks, check-out.

mixin TrackerSessionVisit on Cubit<TrackerSessionState>, TrackerSessionCore {
  Future<Visit?> checkIn(Customer customer, {String? outsideReason}) async {
    final shift = state.shift;
    if (shift == null) {
      _reportError(_shiftMissingMessage);
      return null;
    }
    final gps = await demoGpsFor(customer);
    final visit = await _run(
      () => _repository.checkInVisit(
        customerId: customer.id,
        shiftId: shift.id,
        gps: gps,
        outsideReason: outsideReason,
      ),
    );
    if (visit == null) return null;
    await syncToday();
    emit(state.copyWith(activeVisit: visit));
    await _replaceCart(state.cart.copyWith(customerId: customer.id));
    return visit;
  }

  Future<void> updateVisitTasks(List<VisitTask> tasks) async {
    final visit = state.activeVisit;
    if (visit == null) return;
    final updated = await _run(
      () => _repository.updateVisitTasks(visit.uuid, tasks),
    );
    if (updated == null) return;
    emit(state.copyWith(activeVisit: updated));
  }

  Future<void> toggleTask(String taskId) async {
    final visit = state.activeVisit;
    if (visit == null) return;
    final tasks = [
      for (final task in visit.tasks)
        task.id == taskId ? task.copyWith(done: !task.done) : task,
    ];
    await updateVisitTasks(tasks);
  }

  Future<void> completeTask(String taskId, {String? attachmentName}) async {
    final visit = state.activeVisit;
    if (visit == null) return;
    final tasks = [
      for (final task in visit.tasks)
        task.id == taskId
            ? task.copyWith(done: true, attachmentName: attachmentName)
            : task,
    ];
    await updateVisitTasks(tasks);
  }

  Future<void> refreshActiveVisit() async {
    final visit = state.activeVisit;
    if (visit == null) return;
    try {
      final fresh = await _repository.getVisit(visit.uuid);
      if (fresh != null && !isClosed) emit(state.copyWith(activeVisit: fresh));
    } on TrackerFailure catch (failure) {
      _reportError(failure.message);
    }
  }

  Future<void> checkOut({String? outsideReason}) async {
    final visit = state.activeVisit;
    if (visit == null) return;
    final gps = await _checkOutGps(visit);
    final reason = (outsideReason ?? visit.outsideReason)?.trim();
    final closed = await _run(
      () => _repository.checkOutVisit(
        visit.uuid,
        gps: gps,
        outsideReason: (reason == null || reason.isEmpty) ? null : reason,
      ),
    );
    if (closed == null) return;
    await syncToday();
    emit(state.copyWith(clearVisit: true));
    await _replaceCart(const Cart());
  }

  Future<GpsFix> _checkOutGps(Visit visit) async {
    final customer = state.master?.customers
        .where((candidate) => candidate.id == visit.customerId)
        .firstOrNull;
    if (customer == null) return currentGps();
    return demoGpsFor(customer);
  }
}
