/// HR Mobile API configuration — update paths here when backend changes.
abstract final class ApiConfig {
  static const String baseUrl = 'https://hrapi.girozerp.com/';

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
}
