import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/tracker/data/datasources/tracker_api_paths.dart';
import 'package:giroz_erp/features/tracker/data/datasources/tracker_datasource.dart';
import 'package:giroz_erp/features/tracker/data/models/day_ledger_snapshot.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Remote datasource for the tracker (field force) module.
///
/// Mirrors the field_force `GffApi` surface except `login` / `refresh`
/// (Giroz auth owns the session). The mock-only toggles `online`,
/// `simulateOtherDevice` and `simulateMockGps` are not ported.
class TrackerRemoteDatasource implements TrackerDatasource {
  TrackerRemoteDatasource(
    this._client, {
    this.pollInterval = const Duration(seconds: 15),
  });

  final ApiClient _client;

  /// How often `watch*` streams re-fetch from the server.
  final Duration pollInterval;

  // ── Device / today ──────────────────────────────────────────────────────

  @override
  Future<void> registerDevice({
    required String userId,
    required String deviceId,
  }) async {
    await _post(
      TrackerApiPaths.registerDevice,
      data: {'userId': userId, 'deviceId': deviceId},
    );
  }

  @override
  Future<MasterData> pullToday() async {
    final raw = await _get(TrackerApiPaths.pullToday);
    return MasterData.fromJson(_asObject(raw, 'today data'));
  }

  @override
  Future<DayLedgerSnapshot> pullDayLedger() async {
    final raw = await _get(TrackerApiPaths.pullDayLedger);
    final json = _asObject(raw, 'day ledger');
    final invoicesRaw = json['invoices'];
    final collectionsRaw = json['collections'];
    return DayLedgerSnapshot(
      invoices: [
        if (invoicesRaw is List)
          for (final item in invoicesRaw)
            if (item is Map)
              FieldDocument.fromJson(Map<String, dynamic>.from(item)),
      ],
      collections: [
        if (collectionsRaw is List)
          for (final item in collectionsRaw)
            if (item is Map)
              CollectionEntry.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  // ── Shift ───────────────────────────────────────────────────────────────

  @override
  Future<Shift> attendanceCheckIn({
    required String shiftId,
    required GpsFix gps,
  }) async {
    final raw = await _post(
      TrackerApiPaths.attendanceCheckIn,
      data: {'shiftId': shiftId, 'gps': gps.toJson()},
    );
    return Shift.fromJson(_asObject(raw, 'attendance'));
  }

  @override
  Future<Shift> completeChecklist(String shiftId) async {
    final raw = await _post(
      TrackerApiPaths.completeChecklist,
      data: {'shiftId': shiftId},
    );
    return Shift.fromJson(_asObject(raw, 'checklist'));
  }

  @override
  Future<Shift> settleShift({
    required String shiftId,
    required double cashDeclared,
    required List<StockCountLine> counts,
    required List<String> handedChequeIds,
  }) async {
    final raw = await _post(
      TrackerApiPaths.settleShift,
      data: {
        'shiftId': shiftId,
        'cashDeclared': cashDeclared,
        'counts': [for (final line in counts) line.toJson()],
        'handedChequeIds': handedChequeIds,
      },
    );
    return Shift.fromJson(_asObject(raw, 'settlement'));
  }

  @override
  Future<Shift> confirmCashier(String shiftId) async {
    final raw = await _post(TrackerApiPaths.confirmCashier(shiftId));
    return Shift.fromJson(_asObject(raw, 'cashier confirmation'));
  }

  @override
  Future<LoadRequest> confirmLoad({
    required String loadId,
    required List<LoadLine> lines,
  }) async {
    final raw = await _post(
      TrackerApiPaths.confirmLoad,
      data: {
        'loadId': loadId,
        'lines': [for (final line in lines) line.toJson()],
      },
    );
    return LoadRequest.fromJson(_asObject(raw, 'load confirmation'));
  }

  // ── Visits ──────────────────────────────────────────────────────────────

  @override
  Future<Visit> checkInVisit({
    required String customerId,
    required String shiftId,
    required GpsFix gps,
    String? outsideReason,
  }) async {
    final raw = await _post(
      TrackerApiPaths.checkInVisit,
      data: {
        'customerId': customerId,
        'shiftId': shiftId,
        'gps': gps.toJson(),
        'outsideReason': outsideReason,
      },
    );
    return Visit.fromJson(_asObject(raw, 'visit check-in'));
  }

  @override
  Future<Visit> checkOutVisit(
    String visitUuid, {
    GpsFix? gps,
    String? outsideReason,
  }) async {
    final raw = await _post(
      TrackerApiPaths.checkOutVisit(visitUuid),
      data: {'gps': gps?.toJson(), 'outsideReason': outsideReason},
    );
    return Visit.fromJson(_asObject(raw, 'visit check-out'));
  }

  @override
  Future<Visit> updateVisitTasks(
    String visitUuid,
    List<VisitTask> tasks,
  ) async {
    final raw = await _put(
      TrackerApiPaths.updateVisitTasks(visitUuid),
      data: {
        'tasks': [for (final task in tasks) task.toJson()],
      },
    );
    return Visit.fromJson(_asObject(raw, 'visit tasks'));
  }

  /// Returns `null` when the server answers 404 for this visit.
  @override
  Future<Visit?> getVisit(String visitUuid) async {
    try {
      final raw = await _get(TrackerApiPaths.getVisit(visitUuid));
      final json = jsonMap(raw);
      if (json == null) return null;
      return Visit.fromJson(json);
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<void> pingLocation(LocationPing ping) async {
    await _post(TrackerApiPaths.pingLocation, data: ping.toJson());
  }

  // ── Documents / money ───────────────────────────────────────────────────

  @override
  Future<DocumentPostResult> postDocument({
    required String idempotencyKey,
    required String type,
    required String customerId,
    required String? visitId,
    required Cart cart,
    required String salesmanId,
  }) async {
    final raw = await _post(
      TrackerApiPaths.postDocument,
      data: {
        'idempotencyKey': idempotencyKey,
        'type': type,
        'customerId': customerId,
        'visitId': visitId,
        'cart': cart.toJson(),
        'salesmanId': salesmanId,
      },
    );
    return DocumentPostResult.fromJson(_asObject(raw, 'document'));
  }

  @override
  Future<FieldDocument> cancelInvoice({
    required String invoiceUuid,
    required String reason,
  }) async {
    final raw = await _post(
      TrackerApiPaths.cancelInvoice(invoiceUuid),
      data: {'reason': reason},
    );
    return FieldDocument.fromJson(_asObject(raw, 'cancelled invoice'));
  }

  @override
  Future<FieldDocument> postReplacement({
    required String invoiceUuid,
    required List<ReplacementSwap> swaps,
  }) async {
    final raw = await _post(
      TrackerApiPaths.postReplacement(invoiceUuid),
      data: {
        'swaps': [for (final swap in swaps) swap.toJson()],
      },
    );
    return FieldDocument.fromJson(_asObject(raw, 'replacement'));
  }

  @override
  Future<FieldDocument> bumpPrintCount(String documentUuid) async {
    final raw = await _post(TrackerApiPaths.bumpPrintCount(documentUuid));
    return FieldDocument.fromJson(_asObject(raw, 'print count'));
  }

  @override
  Future<CollectionEntry> postCollection({
    required String customerId,
    required PaymentMethod method,
    required double amount,
    String? invoiceId,
    ChequeReceipt? cheque,
    BankTransferDeclaration? transfer,
  }) async {
    final raw = await _post(
      TrackerApiPaths.postCollection,
      data: {
        'customerId': customerId,
        'method': method.name,
        'amount': amount,
        'invoiceId': invoiceId,
        'cheque': cheque?.toJson(),
        'transfer': transfer?.toJson(),
      },
    );
    return CollectionEntry.fromJson(_asObject(raw, 'collection'));
  }

  @override
  Future<ReturnPostResult> postReturn({
    required String customerId,
    required String originalInvoiceId,
    required List<ReturnLine> lines,
    required String salesmanId,
    required String salesmanName,
  }) async {
    final raw = await _post(
      TrackerApiPaths.postReturn,
      data: {
        'customerId': customerId,
        'originalInvoiceId': originalInvoiceId,
        'lines': [for (final line in lines) line.toJson()],
        'salesmanId': salesmanId,
        'salesmanName': salesmanName,
      },
    );
    return ReturnPostResult.fromJson(_asObject(raw, 'return'));
  }

  @override
  Future<BankTransferDeclaration> matchTransfer({
    required String id,
    required bool matched,
    required String matchedBy,
  }) async {
    final raw = await _post(
      TrackerApiPaths.matchTransfer(id),
      data: {'matched': matched, 'matchedBy': matchedBy},
    );
    return BankTransferDeclaration.fromJson(_asObject(raw, 'transfer match'));
  }

  @override
  Future<Cart> quoteCart(Cart cart, String customerId) async {
    final raw = await _post(
      TrackerApiPaths.quoteCart,
      data: {'customerId': customerId, 'cart': cart.toJson()},
    );
    return Cart.fromJson(_asObject(raw, 'cart quote'));
  }

  @override
  Future<List<CartLine>> lastOrderLines(String customerId) async {
    final raw = await _get(TrackerApiPaths.lastOrderLines(customerId));
    return [for (final item in jsonMaps(raw)) CartLine.fromJson(item)];
  }

  // ── Approvals ───────────────────────────────────────────────────────────

  @override
  Future<ApprovalRequest> requestApproval({
    required ApprovalType type,
    required String salesmanId,
    required String salesmanName,
    required String customerId,
    required String customerName,
    required String summary,
    required double amount,
  }) async {
    final raw = await _post(
      TrackerApiPaths.requestApproval,
      data: {
        'type': type.name,
        'salesmanId': salesmanId,
        'salesmanName': salesmanName,
        'customerId': customerId,
        'customerName': customerName,
        'summary': summary,
        'amount': amount,
      },
    );
    return ApprovalRequest.fromJson(_asObject(raw, 'approval request'));
  }

  @override
  Future<List<ApprovalRequest>> approvalInbox() async {
    final raw = await _get(TrackerApiPaths.approvalInbox);
    return [for (final item in jsonMaps(raw)) ApprovalRequest.fromJson(item)];
  }

  @override
  Future<ApprovalRequest> decideApproval({
    required String id,
    required bool approve,
    String? reason,
  }) async {
    final raw = await _post(
      TrackerApiPaths.decideApproval(id),
      data: {'approve': approve, 'reason': reason},
    );
    return ApprovalRequest.fromJson(_asObject(raw, 'approval decision'));
  }

  /// Polls the inbox and emits the approval with [id] each cycle.
  /// There is no single-approval endpoint yet; cycles where [id] is missing are skipped.
  @override
  Stream<ApprovalRequest> watchApproval(String id) {
    return _poll(() async {
      final inbox = await approvalInbox();
      return inbox.where((approval) => approval.id == id).firstOrNull;
    }).where((approval) => approval != null).cast<ApprovalRequest>();
  }

  @override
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
  }) async {
    final raw = await _post(
      TrackerApiPaths.registerCustomer,
      data: {
        'salesmanId': salesmanId,
        'salesmanName': salesmanName,
        'name': name,
        'nameEn': nameEn,
        'contactName': contactName,
        'phone': phone,
        'altPhone': altPhone,
        'address': address,
        'lat': lat,
        'lng': lng,
        'channel': channel,
        'areaId': areaId,
        'areaName': areaName,
        'areaNameEn': areaNameEn,
        'trn': trn,
        'landmark': landmark,
        'notes': notes,
        'requestedCreditLimit': requestedCreditLimit,
        'suggestedTasks': [for (final task in suggestedTasks) task.toJson()],
      },
    );
    return ApprovalRequest.fromJson(_asObject(raw, 'customer registration'));
  }

  // ── Team (supervisor) ───────────────────────────────────────────────────

  @override
  Future<List<RepPosition>> teamPositions() async {
    final raw = await _get(TrackerApiPaths.teamPositions);
    return [for (final item in jsonMaps(raw)) RepPosition.fromJson(item)];
  }

  @override
  Stream<List<RepPosition>> watchTeamPositions() => _poll(teamPositions);

  @override
  Future<KpiSnapshot> teamKpis() async {
    final raw = await _get(TrackerApiPaths.teamKpis);
    return KpiSnapshot.fromJson(_asObject(raw, 'team KPIs'));
  }

  @override
  Future<void> forceLogoutUser(String userId) async {
    await _post(TrackerApiPaths.forceLogout(userId));
  }

  @override
  Future<List<Customer>> listCustomers() async {
    final raw = await _get(TrackerApiPaths.listCustomers);
    return [for (final item in jsonMaps(raw)) Customer.fromJson(item)];
  }

  // ── Printers / notifications ────────────────────────────────────────────

  @override
  Future<List<DemoPrinter>> printers() async {
    final raw = await _get(TrackerApiPaths.printers);
    return [for (final item in jsonMaps(raw)) DemoPrinter.fromJson(item)];
  }

  @override
  Future<void> connectPrinter(String id) async {
    await _post(TrackerApiPaths.connectPrinter(id));
  }

  @override
  Future<void> bluetoothPrint(String documentUuid) async {
    await _post(TrackerApiPaths.bluetoothPrint(documentUuid));
  }

  /// [audience] is `salesman` or `supervisor`.
  @override
  Future<List<AppNotification>> notificationsFor(String audience) async {
    final raw = await _get(
      TrackerApiPaths.notifications,
      query: {'audience': audience},
    );
    return [for (final item in jsonMaps(raw)) AppNotification.fromJson(item)];
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String audience) {
    return _poll(() => notificationsFor(audience));
  }

  @override
  Future<void> markNotificationsRead(String audience) async {
    await _post(
      TrackerApiPaths.markNotificationsRead,
      data: {'audience': audience},
    );
  }

  // ── Tasks ───────────────────────────────────────────────────────────────

  @override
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
  }) async {
    final raw = await _post(
      TrackerApiPaths.assignTask,
      data: {
        'userId': userId,
        'title': title,
        'kind': kind.name,
        'createdByName': createdByName,
        'areaId': areaId,
        'areaName': areaName,
        'customerId': customerId,
        'customerName': customerName,
        'lat': lat,
        'lng': lng,
        'checklist': [for (final item in checklist) item.toJson()],
        'priority': priority.name,
        'dueAt': dueAt?.toIso8601String(),
        'addToJourney': addToJourney,
        'fromItinerary': fromItinerary,
      },
    );
    return AssignedTask.fromJson(_asObject(raw, 'assigned task'));
  }

  @override
  Future<List<AssignedTask>> assignedTasks(String userId) async {
    final raw = await _get(TrackerApiPaths.assignedTasks(userId));
    return [for (final item in jsonMaps(raw)) AssignedTask.fromJson(item)];
  }

  @override
  Stream<List<AssignedTask>> watchAssignedTasks(String userId) {
    return _poll(() => assignedTasks(userId));
  }

  @override
  Future<AssignedTask> completeAssignedTask(String id) async {
    final raw = await _post(TrackerApiPaths.completeAssignedTask(id));
    return AssignedTask.fromJson(_asObject(raw, 'completed task'));
  }

  // ── Journey ─────────────────────────────────────────────────────────────

  @override
  Future<List<JourneyStop>> journeyForUser(String userId) async {
    final raw = await _get(TrackerApiPaths.journeyForUser(userId));
    return [for (final item in jsonMaps(raw)) JourneyStop.fromJson(item)];
  }

  @override
  Future<List<JourneyStop>> setJourneyForUser({
    required String userId,
    required List<String> customerIds,
    List<List<TaskChecklistItem>> checklists = const [],
    String createdByName = '',
  }) async {
    final raw = await _put(
      TrackerApiPaths.setJourneyForUser(userId),
      data: {
        'customerIds': customerIds,
        'checklists': [
          for (final checklist in checklists)
            [for (final item in checklist) item.toJson()],
        ],
        'createdByName': createdByName,
      },
    );
    return [for (final item in jsonMaps(raw)) JourneyStop.fromJson(item)];
  }

  @override
  Stream<List<JourneyStop>> watchJourney(String userId) {
    return _poll(() => journeyForUser(userId));
  }

  // ── HTTP helpers ────────────────────────────────────────────────────────

  Future<Object?> _get(String path, {Map<String, dynamic>? query}) async {
    final response = await _client.get<dynamic>(path, queryParameters: query);
    return _unwrap(response.data);
  }

  Future<Object?> _post(String path, {Object? data}) async {
    final response = await _client.post<dynamic>(path, data: data);
    return _unwrap(response.data);
  }

  Future<Object?> _put(String path, {Object? data}) async {
    final response = await _client.put<dynamic>(path, data: data);
    return _unwrap(response.data);
  }

  /// Reads the Giroz `{ Success, Message, Data }` envelope; bare bodies pass through.
  Object? _unwrap(Object? body) {
    if (body is! Map) return body;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(
      Map<String, dynamic>.from(body),
    );
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Request failed'),
      );
    }
    return ApiEnvelope.payload(envelope);
  }

  Map<String, dynamic> _asObject(Object? raw, String description) {
    final json = jsonMap(raw);
    if (json == null) {
      throw ApiException(message: 'Empty tracker response: $description');
    }
    return json;
  }

  /// Emits immediately, then re-fetches every [pollInterval].
  /// A failed fetch ends the stream with that error; listeners may resubscribe.
  Stream<T> _poll<T>(Future<T> Function() fetch) async* {
    while (true) {
      yield await fetch();
      await Future<void>.delayed(pollInterval);
    }
  }
}
