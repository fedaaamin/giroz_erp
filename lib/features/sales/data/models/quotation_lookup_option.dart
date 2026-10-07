import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One `Id` / `Name` / `Code` row from quotation form lookups.
class QuotationLookupOption extends Equatable {
  const QuotationLookupOption({
    required this.id,
    required this.name,
    this.code = '',
    this.percentage = 0,
  });

  final String id;
  final String name;
  final String code;
  /// Tax rate percent (e.g. 18 for 18%).
  final double percentage;

  factory QuotationLookupOption.fromJson(Map<String, dynamic> json) {
    return QuotationLookupOption(
      id: jsonText(jsonAt(json, 'Id') ?? jsonAt(json, 'Value')),
      name: jsonText(jsonAt(json, 'Name') ?? jsonAt(json, 'Text')),
      code: jsonText(jsonAt(json, 'Code')),
      percentage: parseTaxPercentage(json),
    );
  }

  @override
  List<Object?> get props => [id, name, code, percentage];
}

/// Reads tax % from common API keys, Code, or digits inside Name.
double parseTaxPercentage(Map<String, dynamic> json) {
  for (final key in const [
    'TaxPercentage',
    'Percentage',
    'Rate',
    'Percent',
    'TaxRate',
    'TaxPercent',
  ]) {
    final parsed = _asPercent(jsonAt(json, key));
    if (parsed > 0) return parsed;
  }

  // Some lookups put the rate in numeric Value while Id is the guid.
  final valueField = jsonAt(json, 'Value');
  if (valueField is num) {
    final fromValue = _asPercent(valueField);
    if (fromValue > 0) return fromValue;
  }

  final fromCode = _asPercent(jsonAt(json, 'Code'));
  if (fromCode > 0) return fromCode;

  final fromName = _percentFromText(jsonText(jsonAt(json, 'Name')));
  if (fromName > 0) return fromName;
  return _percentFromText(jsonText(jsonAt(json, 'Text')));
}

double _asPercent(Object? raw) {
  if (raw == null) return 0;
  if (raw is num) {
    final value = raw.toDouble();
    if (value <= 0) return 0;
    // API sometimes sends 0.18 instead of 18.
    if (value > 0 && value < 1) return value * 100;
    return value;
  }
  return _percentFromText(raw.toString());
}

double _percentFromText(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return 0;
  final cleaned = trimmed.replaceAll('%', '').replaceAll(',', '.').trim();
  final direct = double.tryParse(cleaned);
  if (direct != null && direct > 0) {
    if (direct > 0 && direct < 1) return direct * 100;
    return direct;
  }
  final match = RegExp(r'(\d+(?:\.\d+)?)\s*%?').firstMatch(trimmed);
  if (match == null) return 0;
  final value = double.tryParse(match.group(1) ?? '') ?? 0;
  if (value <= 0) return 0;
  if (value > 0 && value < 1) return value * 100;
  return value;
}
