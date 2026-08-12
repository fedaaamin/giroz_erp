import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_profile_details_args.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/pages/sales_profile_details_page.dart';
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
          _FeaturedCustomerCard(
            customer: hero,
            moneyFmt: _money,
            onTap: () => _openDetails(context, hero),
          ),
          const SizedBox(height: 12),
        ],
        if (grid.isNotEmpty)
          Builder(
            builder: (context) {
              final gridItems = grid.take(2).toList(growable: false);
              return Row(
                children: [
                  for (var i = 0; i < gridItems.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _GridCustomerCard(
                        customer: gridItems[i],
                        moneyFmt: _money,
                        onTap: () => _openDetails(context, gridItems[i]),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }
}

class _FeaturedCustomerCard extends StatelessWidget {
  const _FeaturedCustomerCard({
    required this.customer,
    required this.moneyFmt,
    required this.onTap,
  });

  final SalesTopCustomer customer;
  final NumberFormat moneyFmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF004AC6).withValues(alpha: isDark ? 0.35 : 0.12),
                isDark ? scheme.surfaceContainerHigh : Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : AppColors.outlineVariant.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF004AC6).withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      customer.tier,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                moneyFmt.format(customer.amount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridCustomerCard extends StatelessWidget {
  const _GridCustomerCard({
    required this.customer,
    required this.moneyFmt,
    required this.onTap,
  });

  final SalesTopCustomer customer;
  final NumberFormat moneyFmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : AppColors.outlineVariant.withValues(alpha: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                moneyFmt.format(customer.amount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                customer.tier,
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
