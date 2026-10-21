import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_catalog_item_dropdown_state.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_items_page.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_catalog_item_dropdown_result.dart';

class QuotationCatalogItemDropdown extends StatefulWidget {
  const QuotationCatalogItemDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.catalogItems,
    required this.customerId,
    required this.pageNumber,
    required this.hasNextPage,
    required this.onSelected,
    this.selectedItemId,
    this.valueLabel,
    this.loadItems,
  });

  final String label;
  final String hint;
  final List<QuotationCatalogItem> catalogItems;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final String? selectedItemId;
  final String? valueLabel;
  final ValueChanged<QuotationCatalogItemDropdownResult> onSelected;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
  })? loadItems;

  @override
  State<QuotationCatalogItemDropdown> createState() =>
      QuotationCatalogItemDropdownState();
}
