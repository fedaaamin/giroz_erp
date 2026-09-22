import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_filter_chips.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_filter_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesFilterSheetBody extends StatelessWidget {
  const SalesFilterSheetBody({
    super.key,
    required this.dateRangeType,
    required this.salesPersons,
    required this.customers,
    required this.salesPersonQuery,
    required this.customerQuery,
    required this.allSalesPersons,
    required this.allCustomers,
    required this.softFill,
    required this.dateLabel,
    required this.filtered,
    required this.onDateRangeChanged,
    required this.onSalesPersonQueryChanged,
    required this.onCustomerQueryChanged,
    required this.onSalesPersonToggle,
    required this.onCustomerToggle,
  });

  final SalesDateRangeType? dateRangeType;
  final Set<String> salesPersons;
  final Set<String> customers;
  final TextEditingController salesPersonQuery;
  final TextEditingController customerQuery;
  final List<String> allSalesPersons;
  final List<String> allCustomers;
  final Color softFill;
  final String Function(AppLocalizations l10n, SalesDateRangeType type)
      dateLabel;
  final List<String> Function(List<String> source, String query) filtered;
  final ValueChanged<SalesDateRangeType?> onDateRangeChanged;
  final ValueChanged<String> onSalesPersonQueryChanged;
  final ValueChanged<String> onCustomerQueryChanged;
  final ValueChanged<String> onSalesPersonToggle;
  final ValueChanged<String> onCustomerToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalesFilterSectionTitle(l10n.dateRangeType),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SalesFilterDateChip(
                label: l10n.all,
                selected: dateRangeType == null,
                onTap: () => onDateRangeChanged(null),
              ),
              ...SalesDateRangeType.values.map(
                (e) => SalesFilterDateChip(
                  label: dateLabel(l10n, e),
                  selected: dateRangeType == e,
                  onTap: () => onDateRangeChanged(e),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SalesFilterSectionTitle(
            l10n.crmSelectSalesPerson,
            count: salesPersons.length,
          ),
          const SizedBox(height: 10),
          SalesFilterSearchField(
            controller: salesPersonQuery,
            hint: l10n.search,
            fill: softFill,
            onChanged: onSalesPersonQueryChanged,
          ),
          const SizedBox(height: 10),
          SalesFilterChipGrid(
            options: filtered(allSalesPersons, salesPersonQuery.text),
            selected: salesPersons,
            emptyLabel: l10n.noResults,
            onToggle: onSalesPersonToggle,
          ),
          const SizedBox(height: 22),
          SalesFilterSectionTitle(
            l10n.selectCustomers,
            count: customers.length,
          ),
          const SizedBox(height: 10),
          SalesFilterSearchField(
            controller: customerQuery,
            hint: l10n.search,
            fill: softFill,
            onChanged: onCustomerQueryChanged,
          ),
          const SizedBox(height: 10),
          SalesFilterChipGrid(
            options: filtered(allCustomers, customerQuery.text),
            selected: customers,
            emptyLabel: l10n.noResults,
            onToggle: onCustomerToggle,
          ),
        ],
      ),
    );
  }
}
