import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_sheet_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

class SalesFilterSheetContent extends StatelessWidget {
  const SalesFilterSheetContent({
    super.key,
    required this.loading,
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

  final bool loading;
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
  final ValueChanged<DateTime?> onFromDateChanged;
  final ValueChanged<DateTime?> onToDateChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loading) const LinearProgressIndicator(),
        SalesFilterSheetBody(
          lookups: lookups,
          customers: customers,
          customersPageNumber: customersPageNumber,
          customersHasNextPage: customersHasNextPage,
          loadCustomersPage: loadCustomersPage,
          customerName: customerName,
          datePresetKey: datePresetKey,
          userId: userId,
          customerId: customerId,
          fromDate: fromDate,
          toDate: toDate,
          softFill: softFill,
          onDatePresetChanged: onDatePresetChanged,
          onUserChanged: onUserChanged,
          onCustomerChanged: onCustomerChanged,
          onCustomersPageLoaded: onCustomersPageLoaded,
          onFromDateChanged: onFromDateChanged,
          onToDateChanged: onToDateChanged,
        ),
      ],
    );
  }
}
