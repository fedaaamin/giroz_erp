import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One `Id` / `Name` / `Code` row from quotation form lookups.
class QuotationLookupOption extends Equatable {
  const QuotationLookupOption({
    required this.id,
    required this.name,
    this.code = '',
    this.percentage = 0,
    this.deductionPercentage = 0,
    this.refRatio = 1,
    this.isSmaller = false,
    this.leads = const [],
  });

  final String id;
  final String name;
  final String code;

  /// Tax rate percent (e.g. 18 for 18%).
  final double percentage;

  /// Deduction rate percent from `DeductionPercentage`.
  final double deductionPercentage;

  /// Sales conversion ratio. Missing or zero counts as 1.
  final double refRatio;

  /// True when this UOM is smaller than the base unit.
  final bool isSmaller;

  /// Nested leads on a customer row from `quotations/customers`.
  final List<QuotationLookupOption> leads;

  factory QuotationLookupOption.fromJson(Map<String, dynamic> json) {
    return QuotationLookupOption(
      id: jsonText(jsonAt(json, 'Id') ?? jsonAt(json, 'Value')),
      name: jsonText(jsonAt(json, 'Name') ?? jsonAt(json, 'Text')),
      code: jsonText(jsonAt(json, 'Code')),
      percentage: parseTaxPercentage(json),
      deductionPercentage: parseDeductionPercentage(json),
      refRatio: refRatioOrOne(
        jsonAt(json, 'Ratio') ?? jsonAt(json, 'RefRatio'),
      ),
      isSmaller: jsonFlag(jsonAt(json, 'IsSmaller')),
    );
  }

  /// Tax row. `Id` when present, otherwise `TaxId`.
  factory QuotationLookupOption.fromTaxJson(Map<String, dynamic> json) {
    final id = jsonText(jsonAt(json, 'Id'));
    return QuotationLookupOption(
      id: id.isNotEmpty ? id : jsonText(jsonAt(json, 'TaxId')),
      name: jsonText(jsonAt(json, 'Name') ?? jsonAt(json, 'Text')),
      code: jsonText(jsonAt(json, 'Code')),
      percentage: parseTaxPercentage(json),
      deductionPercentage: parseDeductionPercentage(json),
    );
  }

  /// Customer row from `GET /api/sales/dashboard/customers`.
  factory QuotationLookupOption.fromDashboardCustomerJson(
    Map<String, dynamic> json,
  ) {
    return QuotationLookupOption(
      id: jsonText(jsonAt(json, 'CustomerId')),
      name: jsonText(jsonAt(json, 'Name')),
    );
  }

  /// Customer row from `GET /api/sales/quotations/customers`.
  factory QuotationLookupOption.fromCustomerJson(Map<String, dynamic> json) {
    final displayName = jsonText(jsonAt(json, 'DisplayName'));
    final name = jsonText(jsonAt(json, 'Name'));
    return QuotationLookupOption(
      id: jsonText(jsonAt(json, 'Id')),
      name: displayName.isEmpty ? name : displayName,
      code: jsonText(jsonAt(json, 'Number')),
      leads: [
        for (final lead in jsonMaps(jsonAt(json, 'Leads')))
          QuotationLookupOption.fromJson(lead),
      ],
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    percentage,
    deductionPercentage,
    refRatio,
    isSmaller,
    leads,
  ];
}

/// Missing or zero `RefRatio` matches a ratio of 1.
double refRatioOrOne(Object? raw) {
  if (raw == null) return 1;
  final value = jsonNumber(raw);
  if (value == 0) return 1;
  return value;
}

/// `Percentage` on a tax row, including 0. Other lookups keep the old keys.
double parseTaxPercentage(Map<String, dynamic> json) {
  final percentage = jsonAt(json, 'Percentage');
  if (percentage != null) return _asPercent(percentage);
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

double parseDeductionPercentage(Map<String, dynamic> json) {
  return _asPercent(jsonAt(json, 'DeductionPercentage'));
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
