/// Provisional REST paths for tracker (GffApi surface).
/// Replace with real OpenAPI/Postman paths when backend docs arrive.
abstract final class TrackerApiPaths {
  static const prefix = 'api/v1/tracker';

  static const registerDevice = 'api/v1/device/register';
  static const pullToday = '$prefix/today';
  static const pullDayLedger = '$prefix/day-ledger';
  static const attendanceCheckIn = '$prefix/attendance/check-in';
  static const completeChecklist = '$prefix/attendance/checklist';
  static const confirmLoad = '$prefix/load/confirm';
  static const checkInVisit = '$prefix/visits/check-in';
  static String checkOutVisit(String visitUuid) =>
      '$prefix/visits/$visitUuid/check-out';
  static String updateVisitTasks(String visitUuid) =>
      '$prefix/visits/$visitUuid/tasks';
  static String getVisit(String visitUuid) => '$prefix/visits/$visitUuid';
  static const pingLocation = '$prefix/location/ping';
  static const postDocument = '$prefix/documents';
  static String cancelInvoice(String invoiceUuid) =>
      '$prefix/invoices/$invoiceUuid/cancel';
  static const postCollection = '$prefix/collections';
  static const postReturn = '$prefix/returns';
  static String postReplacement(String invoiceUuid) =>
      '$prefix/invoices/$invoiceUuid/replacement';
  static const requestApproval = '$prefix/approvals';
  static const approvalInbox = '$prefix/approvals/inbox';
  static String decideApproval(String id) => '$prefix/approvals/$id/decide';
  static const teamPositions = '$prefix/team/positions';
  static const teamKpis = '$prefix/team/kpis';
  static const settleShift = '$prefix/shifts/settle';
  static String matchTransfer(String id) => '$prefix/transfers/$id/match';
  static String bumpPrintCount(String documentUuid) =>
      '$prefix/documents/$documentUuid/print';
  static const registerCustomer = '$prefix/customers/register';
  static String confirmCashier(String shiftId) =>
      '$prefix/shifts/$shiftId/cashier-confirm';
  static const quoteCart = '$prefix/cart/quote';
  static String lastOrderLines(String customerId) =>
      '$prefix/customers/$customerId/last-order';
  static const printers = '$prefix/printers';
  static String connectPrinter(String id) => '$prefix/printers/$id/connect';
  static String bluetoothPrint(String documentUuid) =>
      '$prefix/documents/$documentUuid/bluetooth-print';
  static const notifications = '$prefix/notifications';
  static const markNotificationsRead = '$prefix/notifications/read';
  static String forceLogout(String userId) =>
      '$prefix/team/$userId/force-logout';
  static const listCustomers = '$prefix/customers';
  static const assignTask = '$prefix/tasks';
  static String assignedTasks(String userId) => '$prefix/tasks/user/$userId';
  static String completeAssignedTask(String id) => '$prefix/tasks/$id/complete';
  static String journeyForUser(String userId) => '$prefix/journey/$userId';
  static String setJourneyForUser(String userId) => '$prefix/journey/$userId';
}
