import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_price_permissions.dart';

/// Payload from `GET /api/sales/quotations/form-data`.
class QuotationFormLookups extends Equatable {
  const QuotationFormLookups({
    required this.customers,
    required this.paymentTerms,
    required this.paymentMethods,
    required this.currencies,
    required this.taxes,
    required this.baseCurrencyId,
    required this.permissions,
  });

  final List<QuotationLookupOption> customers;
  final List<QuotationLookupOption> paymentTerms;
  final List<QuotationLookupOption> paymentMethods;
  final List<QuotationLookupOption> currencies;
  final List<QuotationLookupOption> taxes;
  final String baseCurrencyId;
  final QuotationPricePermissions permissions;

  factory QuotationFormLookups.fromJson(Map<String, dynamic> json) {
    return QuotationFormLookups(
      customers: _optionsAt(json, 'Customers'),
      paymentTerms: _optionsAt(json, 'PaymentTerms'),
      paymentMethods: _optionsAt(json, 'PaymentMethods'),
      currencies: _optionsAt(json, 'Currencies'),
      taxes: _optionsAt(json, 'Taxes'),
      baseCurrencyId: jsonText(jsonAt(json, 'BaseCurrencyId')),
      permissions: QuotationPricePermissions.fromJson(
        jsonMap(jsonAt(json, 'Permissions')) ?? const {},
      ),
    );
  }

  QuotationLookupOption? optionById(
    List<QuotationLookupOption> options,
    String id,
  ) {
    if (id.trim().isEmpty) return null;
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        customers,
        paymentTerms,
        paymentMethods,
        currencies,
        taxes,
        baseCurrencyId,
        permissions,
      ];
}

List<QuotationLookupOption> _optionsAt(Map<String, dynamic> json, String key) {
  return [
    for (final item in jsonMaps(jsonAt(json, key)))
      QuotationLookupOption.fromJson(item),
  ];
}
