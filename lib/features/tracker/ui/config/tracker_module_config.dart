import 'package:flutter/material.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/day_start_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoices_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/journey_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/more_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/stock_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/approvals_inbox_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/kpi_dashboard_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/supervisor_tasks_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/team_map_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

enum TrackerTabId {
  map,
  kpis,
  tasks,
  approvals,
  home,
  route,
  stock,
  invoices,
  more,
}

class TrackerTabSpec {
  const TrackerTabSpec({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });

  final TrackerTabId id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget Function() builder;
}

/// Role-based Tracker module tabs — same hub shell, different options.
abstract final class TrackerModuleConfig {
  static bool usesManagerHub(UserRole role) => role.isManager;

  static List<TrackerTabSpec> tabsFor(UserRole role, AppLocalizations l10n) {
    if (usesManagerHub(role)) return _managerTabs(l10n);
    return _employeeTabs(l10n);
  }

  static List<TrackerTabSpec> _managerTabs(AppLocalizations l10n) {
    return [
      TrackerTabSpec(
        id: TrackerTabId.map,
        label: l10n.trackerMap,
        icon: Icons.map_outlined,
        selectedIcon: Icons.map_rounded,
        builder: () => const TeamMapPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.kpis,
        label: l10n.trackerKpis,
        icon: Icons.bar_chart_rounded,
        selectedIcon: Icons.bar_chart_rounded,
        builder: () => const KpiDashboardPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.tasks,
        label: l10n.trackerTasks,
        icon: Icons.task_alt_outlined,
        selectedIcon: Icons.task_alt_rounded,
        builder: () => const SupervisorTasksPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.approvals,
        label: l10n.trackerApprovals,
        icon: Icons.approval_outlined,
        selectedIcon: Icons.approval_rounded,
        builder: () => const ApprovalsInboxPage(),
      ),
    ];
  }

  static List<TrackerTabSpec> _employeeTabs(AppLocalizations l10n) {
    return [
      TrackerTabSpec(
        id: TrackerTabId.home,
        label: l10n.trackerHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        builder: () => const DayStartPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.route,
        label: l10n.trackerRoute,
        icon: Icons.route_outlined,
        selectedIcon: Icons.route_rounded,
        builder: () => const JourneyPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.stock,
        label: l10n.trackerStock,
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2_rounded,
        builder: () => const StockPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.invoices,
        label: l10n.trackerInvoices,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
        builder: () => const InvoicesPage(),
      ),
      TrackerTabSpec(
        id: TrackerTabId.more,
        label: l10n.trackerMore,
        icon: Icons.more_horiz_rounded,
        selectedIcon: Icons.more_horiz_rounded,
        builder: () => const MorePage(),
      ),
    ];
  }
}
