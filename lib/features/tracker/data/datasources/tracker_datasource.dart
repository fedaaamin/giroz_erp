import 'package:giroz_erp/features/tracker/data/models/day_ledger_snapshot.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Data source contract for the tracker (field force) module.
///
/// Implemented by the HTTP datasource and by the in-memory mock datasource.
/// `login` / `refresh` are not part of it (Giroz auth owns the session).
abstract class TrackerDatasource {
  // ── Device / today ──────────────────────────────────────────────────────

  Future<void> registerDevice({
    required String userId,
    required String deviceId,
  });

  Future<MasterData> pullToday();

  /// Posted invoices / collections / cheques for the active salesman day.
  Future<DayLedgerSnapshot> pullDayLedger();

  // ── Shift ───────────────────────────────────────────────────────────────

  Future<Shift> attendanceCheckIn({
    required String shiftId,
    required GpsFix gps,
  });

  Future<Shift> completeChecklist(String shiftId);

  Future<Shift> settleShift({
    required String shiftId,
    required double cashDeclared,
    required List<StockCountLine> counts,
    required List<String> handedChequeIds,
  });

  Future<Shift> confirmCashier(String shiftId);

  Future<LoadRequest> confirmLoad({
    required String loadId,
    required List<LoadLine> lines,
  });

  // ── Visits ──────────────────────────────────────────────────────────────

  Future<Visit> checkInVisit({
    required String customerId,
    required String shiftId,
    required GpsFix gps,
    String? outsideReason,
  });

  Future<Visit> checkOutVisit(
    String visitUuid, {
    GpsFix? gps,
    String? outsideReason,
  });

  Future<Visit> updateVisitTasks(String visitUuid, List<VisitTask> tasks);

  /// Returns `null` when the visit does not exist.
  Future<Visit?> getVisit(String visitUuid);

  Future<void> pingLocation(LocationPing ping);

  // ── Documents / money ───────────────────────────────────────────────────

  Future<DocumentPostResult> postDocument({
    required String idempotencyKey,
    required String type,
    required String customerId,
    required String? visitId,
    required Cart cart,
    required String salesmanId,
  });

  Future<FieldDocument> cancelInvoice({
    required String invoiceUuid,
    required String reason,
  });

  Future<FieldDocument> postReplacement({
    required String invoiceUuid,
    required List<ReplacementSwap> swaps,
  });

  Future<FieldDocument> bumpPrintCount(String documentUuid);

  Future<CollectionEntry> postCollection({
    required String customerId,
    required PaymentMethod method,
    required double amount,
    String? invoiceId,
    ChequeReceipt? cheque,
    BankTransferDeclaration? transfer,
  });

  Future<ReturnPostResult> postReturn({
    required String customerId,
    required String originalInvoiceId,
    required List<ReturnLine> lines,
    required String salesmanId,
    required String salesmanName,
  });

  Future<BankTransferDeclaration> matchTransfer({
    required String id,
    required bool matched,
    required String matchedBy,
  });

  Future<Cart> quoteCart(Cart cart, String customerId);

  Future<List<CartLine>> lastOrderLines(String customerId);

  // ── Approvals ───────────────────────────────────────────────────────────

  Future<ApprovalRequest> requestApproval({
    required ApprovalType type,
    required String salesmanId,
    required String salesmanName,
    required String customerId,
    required String customerName,
    required String summary,
    required double amount,
  });

  Future<List<ApprovalRequest>> approvalInbox();

  Future<ApprovalRequest> decideApproval({
    required String id,
    required bool approve,
    String? reason,
  });

  Stream<ApprovalRequest> watchApproval(String id);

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
  });

  // ── Team (supervisor) ───────────────────────────────────────────────────

  Future<List<RepPosition>> teamPositions();

  Stream<List<RepPosition>> watchTeamPositions();

  Future<KpiSnapshot> teamKpis();

  Future<void> forceLogoutUser(String userId);

  Future<List<Customer>> listCustomers();

  // ── Printers / notifications ────────────────────────────────────────────

  Future<List<DemoPrinter>> printers();

  Future<void> connectPrinter(String id);

  Future<void> bluetoothPrint(String documentUuid);

  /// [audience] is `salesman` or `supervisor`.
  Future<List<AppNotification>> notificationsFor(String audience);

  Stream<List<AppNotification>> watchNotifications(String audience);

  Future<void> markNotificationsRead(String audience);

  // ── Tasks ───────────────────────────────────────────────────────────────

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
  });

  Future<List<AssignedTask>> assignedTasks(String userId);

  Stream<List<AssignedTask>> watchAssignedTasks(String userId);

  Future<AssignedTask> completeAssignedTask(String id);

  // ── Journey ─────────────────────────────────────────────────────────────

  Future<List<JourneyStop>> journeyForUser(String userId);

  Future<List<JourneyStop>> setJourneyForUser({
    required String userId,
    required List<String> customerIds,
    List<List<TaskChecklistItem>> checklists = const [],
    String createdByName = '',
  });

  Stream<List<JourneyStop>> watchJourney(String userId);
}
