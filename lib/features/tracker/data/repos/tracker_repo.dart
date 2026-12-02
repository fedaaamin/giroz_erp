import 'dart:async';

import 'package:dio/dio.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tracker/data/datasources/tracker_datasource.dart';
import 'package:giroz_erp/features/tracker/data/models/day_ledger_snapshot.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Human-readable tracker error. Cubits catch this and nothing lower-level.
class TrackerFailure implements Exception {
  const TrackerFailure({
    required this.message,
    this.statusCode,
    this.errors = const [],
  });

  final String message;
  final int? statusCode;
  final List<String> errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Thin wrapper over [TrackerDatasource]; converts all errors to [TrackerFailure].
class TrackerRepo {
  TrackerRepo(this._remote);

  final TrackerDatasource _remote;

  Future<void> registerDevice({
    required String userId,
    required String deviceId,
  }) =>
      _guard(() => _remote.registerDevice(userId: userId, deviceId: deviceId));

  Future<MasterData> pullToday() => _guard(_remote.pullToday);

  Future<DayLedgerSnapshot> pullDayLedger() => _guard(_remote.pullDayLedger);

  Future<Shift> attendanceCheckIn({
    required String shiftId,
    required GpsFix gps,
  }) => _guard(() => _remote.attendanceCheckIn(shiftId: shiftId, gps: gps));

  Future<Shift> completeChecklist(String shiftId) {
    return _guard(() => _remote.completeChecklist(shiftId));
  }

  Future<Shift> settleShift({
    required String shiftId,
    required double cashDeclared,
    required List<StockCountLine> counts,
    required List<String> handedChequeIds,
  }) => _guard(
    () => _remote.settleShift(
      shiftId: shiftId,
      cashDeclared: cashDeclared,
      counts: counts,
      handedChequeIds: handedChequeIds,
    ),
  );

  Future<Shift> confirmCashier(String shiftId) {
    return _guard(() => _remote.confirmCashier(shiftId));
  }

  Future<LoadRequest> confirmLoad({
    required String loadId,
    required List<LoadLine> lines,
  }) => _guard(() => _remote.confirmLoad(loadId: loadId, lines: lines));

  Future<Visit> checkInVisit({
    required String customerId,
    required String shiftId,
    required GpsFix gps,
    String? outsideReason,
  }) => _guard(
    () => _remote.checkInVisit(
      customerId: customerId,
      shiftId: shiftId,
      gps: gps,
      outsideReason: outsideReason,
    ),
  );

  Future<Visit> checkOutVisit(
    String visitUuid, {
    GpsFix? gps,
    String? outsideReason,
  }) => _guard(
    () => _remote.checkOutVisit(
      visitUuid,
      gps: gps,
      outsideReason: outsideReason,
    ),
  );

  Future<Visit> updateVisitTasks(String visitUuid, List<VisitTask> tasks) {
    return _guard(() => _remote.updateVisitTasks(visitUuid, tasks));
  }

  Future<Visit?> getVisit(String visitUuid) {
    return _guard(() => _remote.getVisit(visitUuid));
  }

  Future<void> pingLocation(LocationPing ping) {
    return _guard(() => _remote.pingLocation(ping));
  }

  Future<DocumentPostResult> postDocument({
    required String idempotencyKey,
    required String type,
    required String customerId,
    required String? visitId,
    required Cart cart,
    required String salesmanId,
  }) => _guard(
    () => _remote.postDocument(
      idempotencyKey: idempotencyKey,
      type: type,
      customerId: customerId,
      visitId: visitId,
      cart: cart,
      salesmanId: salesmanId,
    ),
  );

  Future<FieldDocument> cancelInvoice({
    required String invoiceUuid,
    required String reason,
  }) => _guard(
    () => _remote.cancelInvoice(invoiceUuid: invoiceUuid, reason: reason),
  );

  Future<FieldDocument> postReplacement({
    required String invoiceUuid,
    required List<ReplacementSwap> swaps,
  }) => _guard(
    () => _remote.postReplacement(invoiceUuid: invoiceUuid, swaps: swaps),
  );

  Future<FieldDocument> bumpPrintCount(String documentUuid) {
    return _guard(() => _remote.bumpPrintCount(documentUuid));
  }

  Future<CollectionEntry> postCollection({
    required String customerId,
    required PaymentMethod method,
    required double amount,
    String? invoiceId,
    ChequeReceipt? cheque,
    BankTransferDeclaration? transfer,
  }) => _guard(
    () => _remote.postCollection(
      customerId: customerId,
      method: method,
      amount: amount,
      invoiceId: invoiceId,
      cheque: cheque,
      transfer: transfer,
    ),
  );

  Future<ReturnPostResult> postReturn({
    required String customerId,
    required String originalInvoiceId,
    required List<ReturnLine> lines,
    required String salesmanId,
    required String salesmanName,
  }) => _guard(
    () => _remote.postReturn(
      customerId: customerId,
      originalInvoiceId: originalInvoiceId,
      lines: lines,
      salesmanId: salesmanId,
      salesmanName: salesmanName,
    ),
  );

  Future<BankTransferDeclaration> matchTransfer({
    required String id,
    required bool matched,
    required String matchedBy,
  }) => _guard(
    () => _remote.matchTransfer(id: id, matched: matched, matchedBy: matchedBy),
  );

  Future<Cart> quoteCart(Cart cart, String customerId) {
    return _guard(() => _remote.quoteCart(cart, customerId));
  }

  Future<List<CartLine>> lastOrderLines(String customerId) {
    return _guard(() => _remote.lastOrderLines(customerId));
  }

  Future<ApprovalRequest> requestApproval({
    required ApprovalType type,
    required String salesmanId,
    required String salesmanName,
    required String customerId,
    required String customerName,
    required String summary,
    required double amount,
  }) => _guard(
    () => _remote.requestApproval(
      type: type,
      salesmanId: salesmanId,
      salesmanName: salesmanName,
      customerId: customerId,
      customerName: customerName,
      summary: summary,
      amount: amount,
    ),
  );

  Future<List<ApprovalRequest>> approvalInbox() {
    return _guard(_remote.approvalInbox);
  }

  Future<ApprovalRequest> decideApproval({
    required String id,
    required bool approve,
    String? reason,
  }) => _guard(
    () => _remote.decideApproval(id: id, approve: approve, reason: reason),
  );

  Stream<ApprovalRequest> watchApproval(String id) {
    return _guardStream(_remote.watchApproval(id));
  }

  Future<ApprovalRequest> registerCustomer({
    required String salesmanId,
    required String salesmanName,
    required String name,
    required String phone,
    required String address,
    required double lat,
    required double lng,
    required String channel,
    String nameEn = '',
    String contactName = '',
    String altPhone = '',
    String areaId = '',
    String areaName = '',
    String areaNameEn = '',
    String trn = '',
    String landmark = '',
    String notes = '',
    double? requestedCreditLimit,
    List<TaskChecklistItem> suggestedTasks = const [],
  }) => _guard(
    () => _remote.registerCustomer(
      salesmanId: salesmanId,
      salesmanName: salesmanName,
      name: name,
      phone: phone,
      address: address,
      lat: lat,
      lng: lng,
      channel: channel,
      nameEn: nameEn,
      contactName: contactName,
      altPhone: altPhone,
      areaId: areaId,
      areaName: areaName,
      areaNameEn: areaNameEn,
      trn: trn,
      landmark: landmark,
      notes: notes,
      requestedCreditLimit: requestedCreditLimit,
      suggestedTasks: suggestedTasks,
    ),
  );

  Future<List<RepPosition>> teamPositions() => _guard(_remote.teamPositions);

  Stream<List<RepPosition>> watchTeamPositions() {
    return _guardStream(_remote.watchTeamPositions());
  }

  Future<KpiSnapshot> teamKpis() => _guard(_remote.teamKpis);

  Future<void> forceLogoutUser(String userId) {
    return _guard(() => _remote.forceLogoutUser(userId));
  }

  Future<List<Customer>> listCustomers() => _guard(_remote.listCustomers);

  Future<List<DemoPrinter>> printers() => _guard(_remote.printers);

  Future<void> connectPrinter(String id) {
    return _guard(() => _remote.connectPrinter(id));
  }

  Future<void> bluetoothPrint(String documentUuid) {
    return _guard(() => _remote.bluetoothPrint(documentUuid));
  }

  Future<List<AppNotification>> notificationsFor(String audience) {
    return _guard(() => _remote.notificationsFor(audience));
  }

  Stream<List<AppNotification>> watchNotifications(String audience) {
    return _guardStream(_remote.watchNotifications(audience));
  }

  Future<void> markNotificationsRead(String audience) {
    return _guard(() => _remote.markNotificationsRead(audience));
  }

  Future<AssignedTask> assignTask({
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
  }) => _guard(
    () => _remote.assignTask(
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
  );

  Future<List<AssignedTask>> assignedTasks(String userId) {
    return _guard(() => _remote.assignedTasks(userId));
  }

  Stream<List<AssignedTask>> watchAssignedTasks(String userId) {
    return _guardStream(_remote.watchAssignedTasks(userId));
  }

  Future<AssignedTask> completeAssignedTask(String id) {
    return _guard(() => _remote.completeAssignedTask(id));
  }

  Future<List<JourneyStop>> journeyForUser(String userId) {
    return _guard(() => _remote.journeyForUser(userId));
  }

  Future<List<JourneyStop>> setJourneyForUser({
    required String userId,
    required List<String> customerIds,
    List<List<TaskChecklistItem>> checklists = const [],
    String createdByName = '',
  }) => _guard(
    () => _remote.setJourneyForUser(
      userId: userId,
      customerIds: customerIds,
      checklists: checklists,
      createdByName: createdByName,
    ),
  );

  Stream<List<JourneyStop>> watchJourney(String userId) {
    return _guardStream(_remote.watchJourney(userId));
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (error) {
      throw _toFailure(error);
    }
  }

  Stream<T> _guardStream<T>(Stream<T> source) {
    return source.transform(
      StreamTransformer<T, T>.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toFailure(error), stackTrace);
        },
      ),
    );
  }

  TrackerFailure _toFailure(Object error) {
    if (error is TrackerFailure) return error;
    if (error is ApiException) {
      return TrackerFailure(
        message: error.message,
        statusCode: error.statusCode,
        errors: error.errors,
      );
    }
    if (error is DioException) {
      return TrackerFailure(
        message: error.message ?? 'Unexpected network error',
        statusCode: error.response?.statusCode,
      );
    }
    return const TrackerFailure(message: 'Unexpected tracker response');
  }
}
