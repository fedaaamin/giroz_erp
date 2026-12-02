import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/company_config/data/models/company_modules.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Home Modules grid + Favorite Customize categories share this list.
enum DashboardHomeModule {
  crm,
  sales,
  hr,
  taskManager,
  tracker;

  bool isEnabled(CompanyModules modules, ClaimsState claims) => switch (this) {
    DashboardHomeModule.crm => modules.haveCrm && claims.canAccessCrmModule,
    DashboardHomeModule.sales =>
      modules.hasSales && claims.canAccessSalesModule,
    DashboardHomeModule.hr => modules.hasHr && claims.canAccessHrModule,
    DashboardHomeModule.taskManager =>
      modules.hasTasks && claims.canAccessTaskModule,
    DashboardHomeModule.tracker =>
      modules.hasTracker && claims.canAccessTrackerModule,
  };

  static DashboardHomeModule? forNavIndex(int index) => switch (index) {
    1 => DashboardHomeModule.sales,
    2 => DashboardHomeModule.hr,
    3 => DashboardHomeModule.taskManager,
    4 => DashboardHomeModule.crm,
    5 => DashboardHomeModule.tracker,
    _ => null,
  };

  /// Shell tab / route index used by [DashboardPage] `onOpenModule`.
  int get navIndex => switch (this) {
    DashboardHomeModule.crm => 4,
    DashboardHomeModule.sales => 1,
    DashboardHomeModule.hr => 2,
    DashboardHomeModule.taskManager => 3,
    DashboardHomeModule.tracker => 5,
  };

  DashboardWidgetCategory get widgetCategory => switch (this) {
    DashboardHomeModule.crm => DashboardWidgetCategory.crm,
    DashboardHomeModule.sales => DashboardWidgetCategory.sales,
    DashboardHomeModule.hr => DashboardWidgetCategory.hr,
    DashboardHomeModule.taskManager => DashboardWidgetCategory.taskManagement,
    DashboardHomeModule.tracker => DashboardWidgetCategory.tracker,
  };

  IconData get icon => switch (this) {
    DashboardHomeModule.crm => Icons.handshake_outlined,
    DashboardHomeModule.sales => Icons.show_chart_rounded,
    DashboardHomeModule.hr => Icons.badge_outlined,
    DashboardHomeModule.taskManager => Icons.fact_check_outlined,
    DashboardHomeModule.tracker => Icons.location_on_outlined,
  };

  Color get accent => switch (this) {
    DashboardHomeModule.crm || DashboardHomeModule.sales => AppColors.secondary,
    DashboardHomeModule.hr ||
    DashboardHomeModule.taskManager ||
    DashboardHomeModule.tracker => AppColors.accentGreen,
  };

  String gridLabel(AppLocalizations l10n) => switch (this) {
    DashboardHomeModule.crm => l10n.crm,
    DashboardHomeModule.sales => l10n.sales,
    DashboardHomeModule.hr => l10n.hr,
    DashboardHomeModule.taskManager => l10n.taskManager,
    DashboardHomeModule.tracker => l10n.tracker,
  };

  String customizeCategoryLabel(AppLocalizations l10n) => switch (this) {
    DashboardHomeModule.crm => l10n.widgetCategoryCrmDashboard,
    DashboardHomeModule.sales => l10n.widgetCategorySalesDashboard,
    DashboardHomeModule.hr => l10n.widgetCategoryHrDashboard,
    DashboardHomeModule.taskManager => l10n.widgetCategoryTasksDashboard,
    DashboardHomeModule.tracker => l10n.tracker,
  };

  static const List<DashboardHomeModule> all = DashboardHomeModule.values;
}
