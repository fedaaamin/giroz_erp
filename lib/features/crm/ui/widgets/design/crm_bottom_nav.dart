import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_module_bottom_nav.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';
import 'package:giroz_erp/features/claims/crm_nav_access.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmBottomNav extends StatelessWidget {
  const CrmBottomNav({
    super.key,
    required this.index,
    required this.visibleTabs,
    required this.onChanged,
  });

  final int index;
  final List<int> visibleTabs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (visibleTabs.isEmpty) return const SizedBox.shrink();

    return AppModuleBottomNav(
      selectedId: index,
      accent: AppColors.accentAmber,
      onChanged: onChanged,
      tabs: [
        for (final tab in visibleTabs)
          AppModuleNavTab(
            id: tab,
            icon: _iconFor(tab),
            selectedIcon: _selectedIconFor(tab),
            label: _labelFor(tab, l10n),
          ),
      ],
    );
  }

  IconData _iconFor(int tab) {
    return switch (tab) {
      CrmNavAccess.leadsTab => Icons.groups_outlined,
      CrmNavAccess.deletedLeadsTab => Icons.person_off_outlined,
      _ => Icons.grid_view_outlined,
    };
  }

  IconData _selectedIconFor(int tab) {
    return switch (tab) {
      CrmNavAccess.leadsTab => Icons.groups_rounded,
      CrmNavAccess.deletedLeadsTab => Icons.person_off_rounded,
      _ => Icons.grid_view_rounded,
    };
  }

  String _labelFor(int tab, AppLocalizations l10n) {
    return switch (tab) {
      CrmNavAccess.leadsTab => l10n.crm,
      CrmNavAccess.deletedLeadsTab => l10n.crmNavDeletedLeads,
      _ => l10n.dashboard,
    };
  }
}
