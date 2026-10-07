/// HR Mobile API configuration — update paths here when backend changes.
abstract final class ApiConfig {
  static const String baseUrl = 'https://hrapi.girozerp.com/';
  static const String defaultCompanyId =
      'f37c79b7-f634-40b1-ad4e-8f199806830c';

  /// When true, fall back to local mock accounts if remote login fails
  /// (network **or** invalid credentials that match a demo account).
  static const bool useMockAuthFallback = true;

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Auth
  static const String login = '/api/auth/login';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';

  // Profile
  static const String profile = '/api/profile';
  static const String profileDashboard = '/api/profile/dashboard';
  static const String changePassword = '/api/profile/change-password';

  // Attendance
  static const String attendanceCheckIn = '/api/attendance/check-in';
  static const String attendanceCheckOut = '/api/attendance/check-out';
  static const String attendanceToday = '/api/attendance/today';
  static const String attendanceHistory = '/api/attendance/history';
  static const String attendanceSummary = '/api/attendance/summary';
  static const String attendanceValidateLocation =
      '/api/attendance/validate-location';

  // Requests
  static const String requests = '/api/requests';
  static const String requestTypes = '/api/requests/types';
  static String requestById(int id) => '/api/requests/$id';
  static String requestCancel(int id) => '/api/requests/$id/cancel';

  // Payslips
  static const String payslips = '/api/payslips';
  static const String payslipsYearlySummary = '/api/payslips/yearly-summary';
  static String payslipById(int id) => '/api/payslips/$id';
  static String payslipDownload(int id) => '/api/payslips/$id/download';

  // KPI
  static const String kpiScores = '/api/kpi-scores';
  static String kpiScoreById(String id) => '/api/kpi-scores/$id';
  static String kpiScoreFeedback(String id) => '/api/kpi-scores/$id/feedback';

  // Claims
  static const String claimsCrm = '/api/claims/crm';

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
  static const String quotationsCreate = '/api/sales/quotations';
}
