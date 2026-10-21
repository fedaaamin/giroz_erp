import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

class SalesFilterCustomerDropdown extends StatelessWidget {
  const SalesFilterCustomerDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.allLabel,
    required this.customers,
    required this.pageNumber,
    required this.hasNextPage,
    required this.loadPage,
    required this.customerId,
    required this.customerName,
    required this.onSelected,
    required this.onPageLoaded,
  });

  final String label;
  final String hint;
  final String allLabel;
  final List<QuotationLookupOption> customers;
  final int pageNumber;
  final bool hasNextPage;
  final QuotationLookupPageLoader loadPage;
  final String? customerId;
  final String? customerName;
  final ValueChanged<String?> onSelected;
  final ValueChanged<QuotationLookupDropdownResult> onPageLoaded;

  @override
  Widget build(BuildContext context) {
    final selectedId = customerId?.trim() ?? '';
    return QuotationLookupDropdown(
      label: label,
      hint: hint,
      menuMaxHeight: 400,
      useTallestSide: true,
      items: _items(),
      pageNumber: pageNumber,
      hasNextPage: hasNextPage,
      loadPage: loadPage,
      selectedId: selectedId,
      valueLabel: selectedId.isEmpty ? allLabel : customerName,
      onSelected: _select,
      onPageLoaded: onPageLoaded,
    );
  }

  List<QuotationLookupOption> _items() {
    return [
      QuotationLookupOption(id: '', name: allLabel),
      for (final customer in customers)
        if (customer.id.isNotEmpty) customer,
    ];
  }

  void _select(QuotationLookupDropdownResult result) {
    final id = result.selected.id.trim();
    onSelected(id.isEmpty ? null : id);
    onPageLoaded(result);
  }
}
