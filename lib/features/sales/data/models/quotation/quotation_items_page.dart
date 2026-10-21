import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';

/// Paginated page from `GET /api/sales/quotations/items`.
class QuotationItemsPage extends Equatable {
  const QuotationItemsPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  final List<QuotationCatalogItem> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory QuotationItemsPage.fromJson(Map<String, dynamic> json) {
    return QuotationItemsPage(
      items: [
        for (final row in jsonMaps(jsonAt(json, 'Items')))
          QuotationCatalogItem.fromJson(row),
      ],
      pageNumber: jsonNumber(jsonAt(json, 'PageNumber')).toInt(),
      pageSize: jsonNumber(jsonAt(json, 'PageSize')).toInt(),
      totalCount: jsonNumber(jsonAt(json, 'TotalCount')).toInt(),
      totalPages: jsonNumber(jsonAt(json, 'TotalPages')).toInt(),
      hasPreviousPage: jsonFlag(jsonAt(json, 'HasPreviousPage')),
      hasNextPage: jsonFlag(jsonAt(json, 'HasNextPage')),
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
