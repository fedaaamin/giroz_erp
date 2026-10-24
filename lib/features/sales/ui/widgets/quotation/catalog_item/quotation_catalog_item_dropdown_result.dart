import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';

class QuotationCatalogItemDropdownResult {
  const QuotationCatalogItemDropdownResult({
    required this.selectedItem,
    required this.catalogItems,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final QuotationCatalogItem selectedItem;
  final List<QuotationCatalogItem> catalogItems;
  final int pageNumber;
  final bool hasNextPage;
}
