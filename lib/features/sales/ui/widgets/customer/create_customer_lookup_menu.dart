import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerLookupMenu extends StatelessWidget {
  const CreateCustomerLookupMenu({
    super.key,
    required this.label,
    required this.hint,
    required this.options,
    required this.pageNumber,
    required this.hasNextPage,
    required this.loadPage,
    required this.selectedId,
    required this.onSelected,
    this.searchable = false,
  });

  final String label;
  final String hint;
  final List<QuotationLookupOption> options;
  final int pageNumber;
  final bool hasNextPage;
  final QuotationLookupPageLoader loadPage;
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final bool searchable;

  @override
  Widget build(BuildContext context) {
    return QuotationLookupDropdown(
      label: label,
      hint: hint,
      items: options,
      pageNumber: pageNumber,
      hasNextPage: hasNextPage,
      loadPage: loadPage,
      selectedId: selectedId,
      rootOverlay: true,
      useTallestSide: !searchable,
      searchable: searchable,
      searchHint: AppLocalizations.of(context).search,
      onSelected: (result) => onSelected(result.selected.id),
    );
  }
}

Future<QuotationLookupPage> emptyLookupPage(int pageNumber) {
  return Future.value(
    QuotationLookupPage.fromFlatList(const [], pageNumber: pageNumber),
  );
}
