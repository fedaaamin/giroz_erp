import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_module_bottom_nav.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBottomNav extends StatelessWidget {
  const TaskBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.projectScoped = false,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final bool projectScoped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppModuleBottomNav(
      selectedId: index,
      accent: AppColors.secondary,
      onChanged: onChanged,
      tabs: [
        AppModuleNavTab(
          id: 0,
          icon: projectScoped ? Icons.home_outlined : Icons.dashboard_outlined,
          selectedIcon: projectScoped
              ? Icons.home_rounded
              : Icons.dashboard_rounded,
          label: projectScoped ? l10n.home : l10n.dashboard,
        ),
        AppModuleNavTab(
          id: 1,
          icon: Icons.account_tree_outlined,
          selectedIcon: Icons.account_tree_rounded,
          label: l10n.projects,
        ),
        AppModuleNavTab(
          id: 2,
          icon: Icons.view_list_outlined,
          selectedIcon: Icons.view_list_rounded,
          label: l10n.allTasks,
        ),
        AppModuleNavTab(
          id: 3,
          icon: Icons.view_kanban_outlined,
          selectedIcon: Icons.view_kanban_rounded,
          label: l10n.kanban,
        ),
        AppModuleNavTab(
          id: 4,
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          label: l10n.calendarTitle,
        ),
      ],
    );
  }
}
