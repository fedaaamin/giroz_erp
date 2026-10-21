import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_line_item_sheet_state.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_items_page.dart';

Future<SalesOrderLineItem?> showAddQuotationLineItemSheet({
  required BuildContext context,
  required List<QuotationCatalogItem> catalogItems,
  required List<QuotationLookupOption> taxes,
  required String customerId,
  required int pageNumber,
  required bool hasNextPage,
  SalesOrderLineItem? initial,
  String currencyLabel = 'EGP',
  Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
  })? loadItems,
}) {
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => AddQuotationLineItemSheet(
      catalogItems: catalogItems,
      taxes: taxes,
      customerId: customerId,
      pageNumber: pageNumber,
      hasNextPage: hasNextPage,
      initial: initial,
      currencyLabel: currencyLabel,
      loadItems: loadItems,
    ),
  );
}

class AddQuotationLineItemSheet extends StatefulWidget {
  const AddQuotationLineItemSheet({
    super.key,
    required this.catalogItems,
    required this.taxes,
    required this.customerId,
    required this.pageNumber,
    required this.hasNextPage,
    this.initial,
    this.currencyLabel = 'EGP',
    this.loadItems,
  });

  final List<QuotationCatalogItem> catalogItems;
  final List<QuotationLookupOption> taxes;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final SalesOrderLineItem? initial;
  final String currencyLabel;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
  })? loadItems;

  @override
  State<AddQuotationLineItemSheet> createState() =>
      AddQuotationLineItemSheetState();
}
