import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/customer_country.dart';

class CustomerCountryPage {
  const CustomerCountryPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasNextPage,
  });

  final List<CustomerCountry> items;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasNextPage;

  factory CustomerCountryPage.fromPayload(
    Object? raw, {
    required int pageNumber,
    required int pageSize,
  }) {
    final json = raw is Map ? Map<String, dynamic>.from(raw) : null;
    final rows = json == null ? jsonMaps(raw) : _rows(json);
    final items = [for (final row in rows) CustomerCountry.fromJson(row)];
    if (json == null || jsonAt(json, 'Items') == null) {
      return CustomerCountryPage(
        items: items,
        pageNumber: pageNumber,
        pageSize: pageSize,
        totalPages: 1,
        hasNextPage: false,
      );
    }
    return _paged(json, items, pageNumber, pageSize);
  }
}

List<Map<String, dynamic>> _rows(Map<String, dynamic> json) {
  final items = jsonAt(json, 'Items');
  if (items is List) return jsonMaps(items);
  return jsonMaps(json);
}

CustomerCountryPage _paged(
  Map<String, dynamic> json,
  List<CustomerCountry> items,
  int pageNumber,
  int pageSize,
) {
  final reportedPage = jsonNumber(jsonAt(json, 'PageNumber')).toInt();
  final reportedSize = jsonNumber(jsonAt(json, 'PageSize')).toInt();
  final totalPages = jsonNumber(jsonAt(json, 'TotalPages')).toInt();
  final current = reportedPage > 0 ? reportedPage : pageNumber;
  final size = reportedSize > 0 ? reportedSize : pageSize;
  final hasNextFlag = jsonAt(json, 'HasNextPage');
  final fullPage = items.length >= size;
  final flagged = hasNextFlag != null && jsonFlag(hasNextFlag);
  final morePages = totalPages > 0 && current < totalPages;
  return CustomerCountryPage(
    items: items,
    pageNumber: current,
    pageSize: size,
    totalPages: totalPages > 0 ? totalPages : 1,
    hasNextPage: fullPage || flagged || morePages,
  );
}
