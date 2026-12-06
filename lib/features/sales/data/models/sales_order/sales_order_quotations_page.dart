import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_quotation_option.dart';

/// Paged `GET /api/sales/orders/quotations` payload.
class SalesOrderQuotationsPage extends Equatable {
  const SalesOrderQuotationsPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  final List<SalesOrderQuotationOption> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory SalesOrderQuotationsPage.fromJson(Map<String, dynamic> json) {
    final items = [
      for (final row in jsonMaps(jsonAt(json, 'Items')))
        SalesOrderQuotationOption.fromJson(row),
    ];
    final pageNumber = jsonInt(jsonAt(json, 'PageNumber'));
    final pageSize = jsonInt(jsonAt(json, 'PageSize'));
    final totalPages = jsonInt(jsonAt(json, 'TotalPages'));
    final hasNextFlag = jsonAt(json, 'HasNextPage');
    final hasNext = items.length >= (pageSize > 0 ? pageSize : 20)
        ? true
        : (hasNextFlag != null
              ? jsonFlag(hasNextFlag)
              : totalPages > 0 && pageNumber < totalPages);
    return SalesOrderQuotationsPage(
      items: items,
      pageNumber: pageNumber > 0 ? pageNumber : 1,
      pageSize: pageSize > 0 ? pageSize : items.length,
      totalCount: jsonInt(jsonAt(json, 'TotalCount')),
      totalPages: totalPages > 0 ? totalPages : 1,
      hasPreviousPage: jsonFlag(jsonAt(json, 'HasPreviousPage')),
      hasNextPage: hasNext,
    );
  }

  QuotationLookupPage toLookupPage() {
    return QuotationLookupPage(
      items: [for (final item in items) item.toLookupOption()],
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasPreviousPage: hasPreviousPage,
      hasNextPage: hasNextPage,
    );
  }

  @override
  List<Object?> get props => [
    items,
    pageNumber,
    pageSize,
    totalCount,
    totalPages,
    hasPreviousPage,
    hasNextPage,
  ];
}
