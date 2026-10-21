import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

class QuotationLookupDropdownResult {
  const QuotationLookupDropdownResult({
    required this.selected,
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final QuotationLookupOption selected;
  final List<QuotationLookupOption> items;
  final int pageNumber;
  final bool hasNextPage;
}
