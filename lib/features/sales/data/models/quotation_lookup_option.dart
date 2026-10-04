import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One `Text` / `Value` row from quotation form lookups.
class QuotationLookupOption extends Equatable {
  const QuotationLookupOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory QuotationLookupOption.fromJson(Map<String, dynamic> json) {
    return QuotationLookupOption(
      id: jsonText(jsonAt(json, 'Value')),
      name: jsonText(jsonAt(json, 'Text')),
    );
  }

  @override
  List<Object?> get props => [id, name];
}
