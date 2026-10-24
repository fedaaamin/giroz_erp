import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_chips.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_customer_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_date_range.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_from_to_dates.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_lookup_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

class SalesFilterSheetBody extends StatelessWidget {
  const SalesFilterSheetBody({
    super.key,
    required this.lookups,
    required this.customers,
    required this.customersPageNumber,
    required this.customersHasNextPage,
    required this.loadCustomersPage,
    required this.customerName,
    required this.datePresetKey,
    required this.userId,
    required this.customerId,
    required this.fromDate,
    required this.toDate,
    required this.softFill,
    required this.onDatePresetChanged,
    required this.onUserChanged,
    required this.onCustomerChanged,
    required this.onCustomersPageLoaded,
    required this.onFromDateChanged,
    required this.onToDateChanged,
  });

  final DashboardFilterLookups lookups;
  final List<QuotationLookupOption> customers;
  final int customersPageNumber;
  final bool customersHasNextPage;
  final QuotationLookupPageLoader loadCustomersPage;
  final String? customerName;
  final String? datePresetKey;
  final String? userId;
  final String? customerId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final Color softFill;
  final ValueChanged<String?> onDatePresetChanged;
  final ValueChanged<String?> onUserChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<QuotationLookupDropdownResult> onCustomersPageLoaded;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;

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
          SalesFilterDateRange(
            presets: lookups.datePresets,
            selectedKey: datePresetKey,
            allLabel: l10n.all,
            onSelected: onDatePresetChanged,
          ),
          const SizedBox(height: 22),
          SalesFilterLookupField(
            label: l10n.selectUser,
            hint: l10n.pleaseSelect,
            allLabel: l10n.all,
            value: userId,
            options: lookups.users,
            onChanged: onUserChanged,
          ),
          if (lookups.supportsCustomDateRange) ..._dateFields(l10n),
          const SizedBox(height: 22),
          SalesFilterCustomerDropdown(
            label: l10n.selectCustomer,
            hint: l10n.selectCustomerHint,
            allLabel: l10n.all,
            customers: customers,
            pageNumber: customersPageNumber,
            hasNextPage: customersHasNextPage,
            loadPage: loadCustomersPage,
            customerId: customerId,
            customerName: customerName,
            onSelected: onCustomerChanged,
            onPageLoaded: onCustomersPageLoaded,
          ),
        ],
      ),
    );
  }

  List<Widget> _dateFields(AppLocalizations l10n) {
    return [
      const SizedBox(height: 22),
      SalesFilterFromToDates(
        fromLabel: l10n.fromDate,
        toLabel: l10n.toDate,
        hint: l10n.pleaseSelect,
        fromDate: fromDate,
        toDate: toDate,
        softFill: softFill,
        onFromChanged: onFromDateChanged,
        onToChanged: onToDateChanged,
      ),
    ];
  }
}
