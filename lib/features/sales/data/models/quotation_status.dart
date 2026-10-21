import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class QuotationStatus extends Equatable {
  const QuotationStatus({
    required this.id,
    required this.code,
    required this.label,
    required this.severity,
  });

  final String id;
  final String code;
  final String label;
  final String severity;

  factory QuotationStatus.fromJson(Map<String, dynamic> json) {
    return QuotationStatus(
      id: jsonText(jsonAt(json, 'Id')),
      code: jsonText(jsonAt(json, 'Code')),
      label: jsonText(jsonAt(json, 'Label')),
      severity: jsonText(jsonAt(json, 'Severity')),
    );
  }

  @override
  List<Object?> get props => [id, code, label, severity];
}
