import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

class OrderFilterLookups extends Equatable {
  const OrderFilterLookups({
    this.statuses = const [],
    this.salesPersons = const [],
  });

  final List<QuotationLookupOption> statuses;
  final List<QuotationLookupOption> salesPersons;

  factory OrderFilterLookups.fromJson(Map<String, dynamic> json) {
    return OrderFilterLookups(
      statuses: _optionsAt(json, 'Statuses'),
      salesPersons: _optionsAt(json, 'SalesPersons'),
    );
  }

  @override
  List<Object?> get props => [statuses, salesPersons];
}

List<QuotationLookupOption> _optionsAt(Map<String, dynamic> json, String key) {
  return [
    for (final item in jsonMaps(jsonAt(json, key)))
      QuotationLookupOption.fromJson(item),
  ];
}
