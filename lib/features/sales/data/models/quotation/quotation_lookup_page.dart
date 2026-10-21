import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

/// Paged `Items` list for quotation lookup dropdowns.
class QuotationLookupPage extends Equatable {
  const QuotationLookupPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  final List<QuotationLookupOption> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory QuotationLookupPage.fromJson(
    Map<String, dynamic> json, {
    QuotationLookupOption Function(Map<String, dynamic> row)? mapRow,
  }) {
    final mapper = mapRow ?? QuotationLookupOption.fromJson;
    final items = [
      for (final row in jsonMaps(jsonAt(json, 'Items'))) mapper(row),
    ];
    final pageNumber = jsonNumber(jsonAt(json, 'PageNumber')).toInt();
    final pageSize = jsonNumber(jsonAt(json, 'PageSize')).toInt();
    final totalCount = jsonNumber(jsonAt(json, 'TotalCount')).toInt();
    final totalPages = jsonNumber(jsonAt(json, 'TotalPages')).toInt();
    final hasNext = _hasNextLookupPage(
      hasNextFlag: jsonAt(json, 'HasNextPage'),
      itemCount: items.length,
      pageSize: pageSize,
      pageNumber: pageNumber,
      totalPages: totalPages,
    );
    return QuotationLookupPage(
      items: items,
      pageNumber: pageNumber > 0 ? pageNumber : 1,
      pageSize: pageSize > 0 ? pageSize : items.length,
      totalCount: totalCount > 0 ? totalCount : items.length,
      totalPages: totalPages > 0 ? totalPages : 1,
      hasPreviousPage: jsonFlag(jsonAt(json, 'HasPreviousPage')),
      hasNextPage: hasNext,
    );
  }

  /// Flat list (no paging meta) → single page, no more.
  factory QuotationLookupPage.fromFlatList(
    List<QuotationLookupOption> items, {
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return QuotationLookupPage(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: items.length,
      totalPages: 1,
      hasPreviousPage: false,
      hasNextPage: false,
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

/// Full page means another page may exist. A short page trusts `HasNextPage`.
bool _hasNextLookupPage({
  required Object? hasNextFlag,
  required int itemCount,
  required int pageSize,
  required int pageNumber,
  required int totalPages,
}) {
  final size = pageSize > 0 ? pageSize : 20;
  if (itemCount >= size) return true;
  if (hasNextFlag != null) return jsonFlag(hasNextFlag);
  return totalPages > 0 && pageNumber < totalPages;
}
