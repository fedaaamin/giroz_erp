import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

class CustomerCountry extends Equatable {
  const CustomerCountry({
    required this.id,
    required this.name,
    required this.code,
    required this.states,
  });

  final String id;
  final String name;
  final String code;
  final List<QuotationLookupOption> states;

  factory CustomerCountry.fromJson(Map<String, dynamic> json) {
    return CustomerCountry(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Name')),
      code: jsonText(jsonAt(json, 'Code')),
      states: [
        for (final row in _stateRows(jsonAt(json, 'States')))
          QuotationLookupOption(
            id: jsonText(jsonAt(row, 'Id')),
            name: jsonText(jsonAt(row, 'Name')),
          ),
      ],
    );
  }

  QuotationLookupOption toOption() {
    return QuotationLookupOption(id: id, name: name, code: code);
  }

  @override
  List<Object?> get props => [id, name, code, states];
}

List<Map<String, dynamic>> _stateRows(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}
