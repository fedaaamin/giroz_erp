import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/crm_nav_access.dart';
import 'package:giroz_erp/features/crm/ui/widgets/design/crm_bottom_nav_item.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = <(int, IconData, String)>[
      for (final tab in visibleTabs)
        (
          tab,
          _iconFor(tab),
          _labelFor(tab, l10n),
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.92)
          : AppColors.glassLight,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : Colors.white.withValues(alpha: 0.4),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                for (final item in items)
                  Expanded(
                    child: CrmBottomNavItem(
                      selected: item.$1 == index,
                      icon: item.$2,
                      label: item.$3,
                      onTap: () => onChanged(item.$1),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(int tab) {
    return switch (tab) {
      CrmNavAccess.leadsTab => Icons.groups_outlined,
      CrmNavAccess.deletedLeadsTab => Icons.person_off_outlined,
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
