import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

/// One row from `GET /api/sales/orders/quotations`.
class SalesOrderQuotationOption extends Equatable {
  const SalesOrderQuotationOption({
    required this.id,
    required this.quotationNumber,
    required this.customerId,
    required this.customerName,
    this.quotationDate,
    this.totalAmount = 0,
    this.currencyCode = '',
    this.currencyId = '',
    this.itemCount = 0,
  });

  final String id;
  final String quotationNumber;
  final String customerId;
  final String customerName;
  final DateTime? quotationDate;
  final double totalAmount;
  final String currencyCode;
  final String currencyId;
  final int itemCount;

  factory SalesOrderQuotationOption.fromJson(Map<String, dynamic> json) {
    return SalesOrderQuotationOption(
      id: jsonText(jsonAt(json, 'Id')),
      quotationNumber: jsonText(jsonAt(json, 'QuotationNumber')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerName: jsonText(jsonAt(json, 'CustomerName')),
      quotationDate: jsonDate(jsonAt(json, 'QuotationDate')),
      totalAmount: jsonNumber(jsonAt(json, 'TotalAmount')),
      currencyCode: jsonText(jsonAt(json, 'CurrencyCode')),
      currencyId: jsonText(jsonAt(json, 'CurrencyId')),
      itemCount: jsonInt(jsonAt(json, 'ItemCount')),
    );
  }

  QuotationLookupOption toLookupOption() {
    final number = quotationNumber.trim();
    final customer = customerName.trim();
    final label = customer.isEmpty
        ? number
        : (number.isEmpty ? customer : '$number · $customer');
    return QuotationLookupOption(id: id, name: label, code: quotationNumber);
  }

  @override
  List<Object?> get props => [
    id,
    quotationNumber,
    customerId,
    customerName,
    quotationDate,
    totalAmount,
    currencyCode,
    currencyId,
    itemCount,
  ];
}
