import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_line_item_sheet_state.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

Future<SalesOrderLineItem?> showAddSalesOrderLineItemSheet({
  required BuildContext context,
  SalesOrderLineItem? initial,
  String currency = 'EGP',
  String customerId = '',
  List<QuotationCatalogItem> catalogItems = const [],
  List<QuotationLookupOption> taxes = const [],
  int itemsPageNumber = 1,
  bool itemsHasNextPage = false,
}) {
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => AddSalesOrderLineItemSheet(
      initial: initial,
      currency: currency,
      customerId: customerId,
      catalogItems: catalogItems,
      taxes: taxes,
      itemsPageNumber: itemsPageNumber,
      itemsHasNextPage: itemsHasNextPage,
    ),
  );
}

class AddSalesOrderLineItemSheet extends StatefulWidget {
  const AddSalesOrderLineItemSheet({
    super.key,
    this.initial,
    this.currency = 'EGP',
    this.customerId = '',
    this.catalogItems = const [],
    this.taxes = const [],
    this.itemsPageNumber = 1,
    this.itemsHasNextPage = false,
  });

  final SalesOrderLineItem? initial;
  final String currency;
  final String customerId;
  final List<QuotationCatalogItem> catalogItems;
  final List<QuotationLookupOption> taxes;
  final int itemsPageNumber;
  final bool itemsHasNextPage;

  @override
  State<AddSalesOrderLineItemSheet> createState() =>
      AddSalesOrderLineItemSheetState();
}
