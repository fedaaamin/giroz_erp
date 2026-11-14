import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/hr/ui/config/hr_module_config.dart';

/// Claim checks for HR module tabs and actions.
abstract final class HrClaimAccess {
  static bool canSeeOverview(ClaimsState claims) =>
      claims.allows(GirozClaim.hrDashboard);

  static bool canSeeEmployees(ClaimsState claims) =>
      claims.allows(GirozClaim.employeelist);

  static bool canSeeManagerAttendance(ClaimsState claims) =>
      claims.allows(GirozClaim.generalattendance);

  static bool canSeeMyAttendance(ClaimsState claims) =>
      claims.allows(GirozClaim.userAttendanceMyat);

  static bool canSeePayroll(ClaimsState claims) =>
      claims.allows(GirozClaim.payrolllist);

  /// Manager hub only when all four surface claims are present together.
  static bool hasFullManagerHrSurfaceClaims(ClaimsState claims) =>
      canSeeOverview(claims) &&
      canSeeEmployees(claims) &&
      canSeeManagerAttendance(claims) &&
      canSeePayroll(claims);

  static bool canSeePayslips(ClaimsState claims) =>
      claims.allows(GirozClaim.userPayslipMyps);

  static bool canSeeLeaveRequests(ClaimsState claims) =>
      claims.allows(GirozClaim.leaveRequestList);

  static bool canSeeMyRequests(ClaimsState claims) =>
      claims.allows(GirozClaim.userRequestMyreq);

  static bool canSeeKpi(ClaimsState claims) =>
      claims.allows(GirozClaim.kpiScoreList);

  static bool canAddEmployee(ClaimsState claims) => claims.allowsAll(const [
    GirozClaim.employeecreate,
    GirozClaim.employeeform,
  ]);

  static bool canOpenEmployeeDetails(ClaimsState claims) =>
      claims.allows(GirozClaim.employeeform);

  static bool canEditEmployee(ClaimsState claims) =>
      claims.allows(GirozClaim.employeeedit);

  static bool canEditPayrollForm(ClaimsState claims) =>
      claims.allows(GirozClaim.payrollform);

  static bool canConfirmPayslips(ClaimsState claims) =>
      claims.allows(GirozClaim.confirmpayslips);

  static bool canCreateLeaveRequest(ClaimsState claims) =>
      claims.allows(GirozClaim.createLeaveRequest) ||
      claims.allows(GirozClaim.requestcreate);

  static bool canApproveLeaveRequest(ClaimsState claims) =>
      claims.allows(GirozClaim.approveLeaveRequest);

  static bool canRejectLeaveRequest(ClaimsState claims) =>
      claims.allows(GirozClaim.rejectLeaveRequest);

  static bool canApproveRequest(ClaimsState claims) =>
      claims.allows(GirozClaim.requestapprove);

  static bool canRejectRequest(ClaimsState claims) =>
      claims.allows(GirozClaim.requestreject);

  static bool canApproveThisRequest(
    ClaimsState claims, {
    required bool isLeave,
  }) => isLeave ? canApproveLeaveRequest(claims) : canApproveRequest(claims);

  static bool canRejectThisRequest(
    ClaimsState claims, {
    required bool isLeave,
  }) => isLeave ? canRejectLeaveRequest(claims) : canRejectRequest(claims);

  static bool canEditKpiScore(ClaimsState claims) =>
      claims.allows(GirozClaim.kpiScoreForm);

  static bool canReviewKpiScores(ClaimsState claims) =>
      claims.allows(GirozClaim.reviewKpiScores);

  static bool canSeeTab(ClaimsState claims, HrTabId tabId) => switch (tabId) {
    HrTabId.overview => canSeeOverview(claims),
    HrTabId.employees => canSeeEmployees(claims),
    HrTabId.attendance =>
      canSeeManagerAttendance(claims) || canSeeMyAttendance(claims),
    HrTabId.payroll => canSeePayroll(claims),
    HrTabId.payslips => canSeePayslips(claims),
    HrTabId.leaveRequests =>
      canSeeLeaveRequests(claims) || canSeeMyRequests(claims),
    HrTabId.myRequests => canSeeMyRequests(claims),
    HrTabId.kpi => canSeeKpi(claims),
  };
}
