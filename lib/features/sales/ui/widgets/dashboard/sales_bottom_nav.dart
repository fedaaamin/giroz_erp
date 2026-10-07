import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/sales_quote_nav_access.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_bottom_nav_item.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = <(int, IconData, String)>[
      for (final tab in visibleTabs)
        (tab, _iconFor(tab), _labelFor(tab, l10n)),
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
                  : AppColors.outlineVariant.withValues(alpha: 0.5),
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
            height: 64,
            child: Row(
              children: [
                for (final item in items)
                  Expanded(
                    child: SalesBottomNavItem(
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
      SalesQuoteNavAccess.quotationsTab => Icons.request_quote_outlined,
      SalesQuoteNavAccess.ordersTab => Icons.shopping_bag_outlined,
      SalesQuoteNavAccess.deliveriesTab => Icons.local_shipping_outlined,
      SalesQuoteNavAccess.returnsTab => Icons.assignment_return_outlined,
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
