import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_module_bottom_nav.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';
import 'package:giroz_erp/features/claims/sales_quote_nav_access.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesBottomNav extends StatelessWidget {
  const SalesBottomNav({
    super.key,
    required this.index,
    required this.visibleTabs,
    required this.onChanged,
  });

  final int index;
  final List<int> visibleTabs;
  final ValueChanged<int> onChanged;

  static const _accent = Color(0xFF0F766E);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (visibleTabs.isEmpty) return const SizedBox.shrink();

    return AppModuleBottomNav(
      selectedId: index,
      accent: _accent,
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
      SalesQuoteNavAccess.quotationsTab => Icons.request_quote_outlined,
      SalesQuoteNavAccess.ordersTab => Icons.shopping_bag_outlined,
      SalesQuoteNavAccess.deliveriesTab => Icons.local_shipping_outlined,
      SalesQuoteNavAccess.returnsTab => Icons.assignment_return_outlined,
      _ => Icons.grid_view_outlined,
    };
  }

  IconData _selectedIconFor(int tab) {
    return switch (tab) {
      SalesQuoteNavAccess.quotationsTab => Icons.request_quote_rounded,
      SalesQuoteNavAccess.ordersTab => Icons.shopping_bag_rounded,
      SalesQuoteNavAccess.deliveriesTab => Icons.local_shipping_rounded,
      SalesQuoteNavAccess.returnsTab => Icons.assignment_return_rounded,
      _ => Icons.grid_view_rounded,
    };
  }

  String _labelFor(int tab, AppLocalizations l10n) {
    return switch (tab) {
      SalesQuoteNavAccess.quotationsTab => l10n.quotes,
      SalesQuoteNavAccess.ordersTab => l10n.orders,
      SalesQuoteNavAccess.deliveriesTab => l10n.logistics,
      SalesQuoteNavAccess.returnsTab => l10n.returns,
      _ => l10n.dashboard,
    };
  }
}
