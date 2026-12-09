/// HR Mobile API configuration — update paths here when backend changes.
abstract final class ApiConfig {
  static const String baseUrl = 'https://hrapi.girozerp.com/';
  static const String defaultCompanyId = 'f37c79b7-f634-40b1-ad4e-8f199806830c';

  /// When true, fall back to local mock accounts if remote login fails
  /// (network **or** invalid credentials that match a demo account).
  static const bool useMockAuthFallback = true;

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Auth
  static const String login = '/api/auth/login';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String companyConfigurations =
      '/api/auth/company/configurations';

  // Profile
  static const String profile = '/api/profile';
  static const String profileDashboard = '/api/profile/dashboard';
  static const String changePassword = '/api/profile/change-password';
  static const String profileTeam = '/api/profile/team';
  static String profileTeamById(String employeeId) =>
      '/api/profile/team/$employeeId';
  static const String profileFiltersLookup = '/api/profile/filters-lookup';

  // Attendance
  static const String attendanceCheckIn = '/api/attendance/check-in';
  static const String attendanceCheckOut = '/api/attendance/check-out';
  static const String attendanceToday = '/api/attendance/today';
  static const String attendanceHistory = '/api/attendance/history';
  static const String attendanceTeamHistory = '/api/attendance/team/history';
  static const String attendanceSummary = '/api/attendance/summary';
  static const String attendanceFiltersLookup =
      '/api/attendance/filters-lookup';
  static const String attendanceValidateLocation =
      '/api/attendance/validate-location';
  static const String hrDashboard = '/api/hr/dashboard';
  static const String attendanceTracking =
      '/api/hr/dashboard/attendance-tracking';
  static const String hrDashboardFiltersLookup =
      '/api/hr/dashboard/filters-lookup';

  // Requests
  static const String requests = '/api/requests';
  static const String requestsTeam = '/api/requests/team';
  static const String requestsTeamPendingCount =
      '/api/requests/team/pending-count';
  static const String requestsFiltersLookup = '/api/requests/filters-lookup';
  static const String requestTypes = '/api/requests/types';
  static String requestById(int id) => '/api/requests/$id';
  static String requestCancel(int id) => '/api/requests/$id/cancel';
  static String requestApprove(int id) => '/api/requests/$id/approve';
  static String requestReject(int id) => '/api/requests/$id/reject';
  static const String requestRejectReasons = '/api/requests/reject-reasons';

  // Payslips
  static const String payslips = '/api/payslips';
  static const String payslipsTeam = '/api/payslips/team';
  static String payslipsTeamById(String id) => '/api/payslips/team/$id';
  static const String payslipsYearlySummary = '/api/payslips/yearly-summary';
  static String payslipById(int id) => '/api/payslips/$id';
  static String payslipDownload(int id) => '/api/payslips/$id/download';

  // KPI
  static const String kpiScores = '/api/kpi-scores';
  static const String kpiScoresTeam = '/api/kpi-scores/team';
  static const String kpiScoresFiltersLookup = '/api/kpi-scores/filters-lookup';
  static String kpiScoreById(String id) => '/api/kpi-scores/$id';
  static String kpiScoreTeamById(String id) => '/api/kpi-scores/team/$id';
  static String kpiScoreTeamConfirm(String id) =>
      '/api/kpi-scores/team/$id/confirm';
  static String kpiScoreFeedback(String id) => '/api/kpi-scores/$id/feedback';

  // Tasks
  /// Static files base for task attachments (`FilePath` from API).
  static const String taskFilesBaseUrl =
      'https://dev.girozerp.com/taskManagmentsystemmodule';
  static const String tasks = '/api/tasks';
  static const String tasksWithSubs = '/api/tasks/with-subs';
  static const String tasksList = '/api/tasks/list';
  static const String tasksAll = '/api/tasks/all';
  static const String tasksCalendar = '/api/tasks/calendar';
  static String taskById(int id) => '/api/tasks/$id';
  static String taskAssignees(int id) => '/api/tasks/$id/assignees';
  static String taskTrackedTime(int id) => '/api/tasks/$id/tracked-time';
  static String taskAttachments(int id) => '/api/tasks/$id/attachments';
  static String taskComments(int id) => '/api/tasks/$id/comments';
  static String taskCommentById(int taskId, int commentId) =>
      '/api/tasks/$taskId/comments/$commentId';
  static String taskCommentReplies(int taskId, int commentId) =>
      '/api/tasks/$taskId/comments/$commentId/replies';
  static String taskCommentReplyById(int taskId, int replyId) =>
      '/api/tasks/$taskId/comments/replies/$replyId';
  static const String tasksProjects = '/api/tasks/projects';
  static String tasksProjectById(int id) => '/api/tasks/projects/$id';
  static const String tasksProjectsFiltersLookup =
      '/api/tasks/projects/filters-lookup';
  static const String tasksStatuses = '/api/tasks/statuses';
  static const String tasksStatus = '/api/tasks/status';
  static const String tasksDashboardWidgets = '/api/tasks/dashboard/widgets';
  static const String tasksDashboardStatusData =
      '/api/tasks/dashboard/status-data';
  static const String tasksDashboardStatusDataByUsers =
      '/api/tasks/dashboard/status-data-by-users';

  // Claims
  static const String claimsUserClaims = '/api/claims/User/Claims';

  // CRM
  static const String leadDashboardAll = '/api/lead-dashboard/all';
  // static const String leadDashboardStages = '/api/lead-dashboard/stages';
  static const String leads = '/api/leads';
  static const String leadsCards = '/api/leads/cards';
  static const String leadsLookupForForm = '/api/leads/LookupForForm';
  static const String leadsLookupForForm2 = '/api/leads/LookupForForm2';
  static const String leadsDeleted = '/api/leads/deleted';
  static const String leadsDeletedReasons =
      '/api/leads/LookUpBindingForApiDeletedReasons';
  static const String leadsHistory = '/api/leads/history';

  static String leadById(String id) => '/api/leads/$id';
  static String leadStatus(String id) => '/api/leads/status/$id';
  static String leadComments(String historyLineId) =>
      '/api/leads/comments/$historyLineId';
  static String leadHistoryComment(String historyId) =>
      '/api/leads/history/comments/$historyId';

  // Quotations
  static const String quotationsFormData = '/api/sales/quotations/form-data';
  static const String quotationsItems = '/api/sales/quotations/items';
  static const String quotationsCustomers = '/api/sales/quotations/customers';
  static const String quotations = '/api/sales/quotations';
  static const String quotationsFiltersLookup =
      '/api/sales/quotations/filters-lookup';
  static String quotationById(String id) => '/api/sales/quotations/$id';
  static String quotationPdf(String id) => '/api/sales/quotations/$id/pdf';
  static String quotationConfirm(String id) =>
      '/api/sales/quotations/$id/confirm';
  static String quotationConvertToOrder(String id) =>
      '/api/sales/quotations/$id/convert-to-order';

  // Sales orders
  static const String salesOrders = '/api/sales/orders';
  static const String ordersFiltersLookup = '/api/sales/orders/filters-lookup';
  static const String ordersFormData = '/api/sales/orders/form-data';
  static const String ordersCustomers = '/api/sales/orders/customers';

  /// Catalog items for sales-order line picker.
  static const String ordersItems = '/api/sales/orders/items';
  static const String ordersQuotations = '/api/sales/orders/quotations';
  static String orderById(String id) => '/api/sales/orders/$id';
  static String orderConfirm(String id) => '/api/sales/orders/$id/confirm';
  static String orderCancel(String id) => '/api/sales/orders/$id/cancel';
  static String orderPdf(String id) => '/api/sales/orders/$id/pdf';
  static String orderDeliverableItems(String id) =>
      '/api/sales/orders/$id/deliverable-items';
  static String orderQuotationItems(String quotationId) =>
      '/api/sales/orders/quotation-items/$quotationId';

  static const String salesDashboard = '/api/sales/dashboard';
  static const String dashboardFiltersLookup =
      '/api/sales/dashboard/filters-lookup';
  static const String dashboardCustomers = '/api/sales/dashboard/customers';

  static const String salesReturns = '/api/sales/returns';
  static const String returnEligibleDeliveries =
      '/api/sales/returns/eligible-deliveries';
  static const String returnCustomers = '/api/sales/returns/customers';
  static String returnById(String id) => '/api/sales/returns/$id';
  static String returnConfirm(String id) => '/api/sales/returns/$id/confirm';
  static String returnCancel(String id) => '/api/sales/returns/$id/cancel';
  static String returnReceive(String id) => '/api/sales/returns/$id/receive';
  static String returnPdf(String id) => '/api/sales/returns/$id/pdf';
  static String returnableItems(String deliveryId) =>
      '/api/sales/returns/returnable-items/$deliveryId';
  static String returnItem(String id, String itemId) =>
      '/api/sales/returns/$id/items/$itemId';

  // Sales deliveries
  static const String salesDeliveries = '/api/sales/deliveries';
  static String deliveryById(String id) => '/api/sales/deliveries/$id';
  static String deliveryConfirm(String id) =>
      '/api/sales/deliveries/$id/confirm';
  static String deliveryCancel(String id) => '/api/sales/deliveries/$id/cancel';
  static String deliveryDate(String id) => '/api/sales/deliveries/$id/date';
  static String deliveryPdf(String id) => '/api/sales/deliveries/$id/pdf';

  static const String countries = '/api/countries';
  static const String paymentTerms = '/api/payment-terms';
  static const String customers = '/api/customers';
}
