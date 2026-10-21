import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class ReturnCustomer extends Equatable {
  const ReturnCustomer({
    required this.id,
    required this.name,
    this.number = '',
    this.code = '',
  });

  final String id;
  final String name;
  final String number;
  final String code;

  factory ReturnCustomer.fromJson(Map<String, dynamic> json) {
    return ReturnCustomer(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Name')),
      number: jsonText(jsonAt(json, 'Number')),
      code: jsonText(jsonAt(json, 'Code')),
    );
  }

  @override
  List<Object?> get props => [id, name, number, code];
}
