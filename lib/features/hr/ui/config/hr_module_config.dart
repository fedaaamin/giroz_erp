import 'package:flutter/material.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/claims/hr_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/hr/ui/screens/employee_view/employee_hr_dashboard_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/manager_view/employees_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/employee_view/employee_payslips_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/manager_view/hr_dashboard_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/manager_view/payroll_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/attendance_tab_view.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/attendance/my_attendance_tab_view.dart';
import 'package:giroz_erp/features/hr_requests/ui/screens/hr_requests_page.dart';
import 'package:giroz_erp/features/hr_requests/ui/screens/my_requests_page.dart';
import 'package:giroz_erp/features/kpi/ui/screens/employee_kpi_page.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_kpi_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum HrTabId {
  overview,
  employees,
  attendance,
  payroll,
  leaveRequests,
  myRequests,
  kpi,
  payslips,
}

class HrTabSpec {
  const HrTabSpec({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });

  final HrTabId id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function({
    required VoidCallback? onHome,
    required VoidCallback? onAvatar,
  }) builder;
}

/// Role-based HR module tabs — same hub shell, different options.
abstract final class HrModuleConfig {
  static bool usesManagerHub(UserRole role, [ClaimsState? claims]) {
    if (claims == null) return role.isManager;
    return HrClaimAccess.hasFullManagerHrSurfaceClaims(claims);
  }

  static List<HrTabSpec> tabsFor(
    UserRole role,
    AppLocalizations l10n, [
    ClaimsState? claims,
  ]) {
    final useManagerHub = usesManagerHub(role, claims);
    final base = useManagerHub ? _managerTabs(l10n) : _employeeTabs(l10n);
    if (claims == null) return base;
    return [
      for (final tab in base)
        if (!useManagerHub && tab.id == HrTabId.overview)
          tab
        else if (HrClaimAccess.canSeeTab(claims, tab.id))
          tab,
    ];
  }

  static List<HrTabSpec> _managerTabs(AppLocalizations l10n) {
    return [
      HrTabSpec(
        id: HrTabId.overview,
        label: l10n.dashboard,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        builder: ({onHome, onAvatar}) => const HrDashboardPage(),
      ),
      HrTabSpec(
        id: HrTabId.employees,
        label: l10n.employees,
        icon: Icons.badge_outlined,
        selectedIcon: Icons.badge_rounded,
        builder: ({onHome, onAvatar}) => const EmployeesPage(),
      ),
      HrTabSpec(
        id: HrTabId.attendance,
        label: l10n.attendance,
        icon: Icons.access_time_rounded,
        selectedIcon: Icons.access_time_filled_rounded,
        builder: ({onHome, onAvatar}) => AttendanceTabView(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.payroll,
        label: l10n.payroll,
        icon: Icons.payments_rounded,
        selectedIcon: Icons.payments_rounded,
        builder: ({onHome, onAvatar}) => PayrollPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.kpi,
        label: l10n.hrKpi,
        icon: Icons.bar_chart_rounded,
        selectedIcon: Icons.bar_chart_rounded,
        builder: ({onHome, onAvatar}) => ManagerKpiPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.leaveRequests,
        label: l10n.leaveRequests,
        icon: Icons.pending_actions_outlined,
        selectedIcon: Icons.pending_actions_rounded,
        builder: ({onHome, onAvatar}) => HrRequestsPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
    ];
  }

  static List<HrTabSpec> _employeeTabs(AppLocalizations l10n) {
    return [
      HrTabSpec(
        id: HrTabId.overview,
        label: l10n.dashboard,
        icon: Icons.grid_view_rounded,
        selectedIcon: Icons.grid_view_rounded,
        builder: ({onHome, onAvatar}) => const EmployeeHrDashboardPage(),
      ),
      HrTabSpec(
        id: HrTabId.myRequests,
        label: l10n.employeeRequests,
        icon: Icons.description_outlined,
        selectedIcon: Icons.description_rounded,
        builder: ({onHome, onAvatar}) => MyRequestsPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.attendance,
        label: l10n.attendance,
        icon: Icons.fingerprint_outlined,
        selectedIcon: Icons.fingerprint,
        builder: ({onHome, onAvatar}) => MyAttendanceTabView(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.kpi,
        label: l10n.hrKpi,
        icon: Icons.bar_chart_rounded,
        selectedIcon: Icons.bar_chart_rounded,
        builder: ({onHome, onAvatar}) => EmployeeKpiPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
      HrTabSpec(
        id: HrTabId.payslips,
        label: l10n.payslips,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        builder: ({onHome, onAvatar}) => EmployeePayslipsPage(
          onHome: onHome,
          onAvatar: onAvatar,
        ),
      ),
    ];
  }
}
