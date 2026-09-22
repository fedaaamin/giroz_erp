import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_profile_details_args.dart';
import 'package:giroz_erp/features/sales/presentation/pages/sales_profile_details_page.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_featured_customer_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_top_customers_grid.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesTopCustomersSection extends StatelessWidget {
  const SalesTopCustomersSection({
    super.key,
    required this.customers,
    this.onViewAll,
    this.onCustomerTap,
    this.showFavorite = true,
  });

  final List<SalesTopCustomer> customers;
  final VoidCallback? onViewAll;
  final ValueChanged<SalesTopCustomer>? onCustomerTap;
  final bool showFavorite;

  void _openDetails(BuildContext context, SalesTopCustomer customer) {
    if (onCustomerTap != null) {
      onCustomerTap!(customer);
      return;
    }
    openSalesProfileDetails(
      context,
      SalesProfileDetailsArgs(
        kind: SalesProfileKind.customer,
        name: customer.name,
        amount: customer.amount,
        subtitle: customer.tier,
      ),
    );
  }

  static final _money = NumberFormat.compactCurrency(
    locale: 'en',
    symbol: '\$',
    decimalDigits: 1,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final featured = customers.where((c) => c.featured).toList();
    final rest = customers.where((c) => !c.featured).toList();
    final hero = featured.isNotEmpty
        ? featured.first
        : (customers.isNotEmpty ? customers.first : null);
    final grid = featured.isNotEmpty ? rest : customers.skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.topCustomers,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            if (showFavorite)
              const WidgetFavoriteButton(
                type: DashboardWidgetType.salesTopCustomers,
              ),
            if (onViewAll != null)
              TextButton(
                onPressed: onViewAll,
                child: Text(l10n.viewAll),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (hero != null) ...[
          SalesFeaturedCustomerCard(
            customer: hero,
            moneyFmt: _money,
            onTap: () => _openDetails(context, hero),
          ),
          const SizedBox(height: 12),
        ],
        if (grid.isNotEmpty)
          SalesTopCustomersGrid(
            customers: grid,
            moneyFmt: _money,
            onCustomerTap: (c) => _openDetails(context, c),
          ),
      ],
    );
  }
}
