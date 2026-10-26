import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_payload.dart';

/// Body for `POST /api/sales/quotations`.
class QuotationCreateRequest {
  const QuotationCreateRequest({
    required this.customerId,
    required this.currencyId,
    required this.dateStart,
    required this.dateExpired,
    required this.leadId,
    required this.salesId,
    required this.lineItems,
    this.paymentTermId = '',
    this.paymentMethodId = '',
    this.description = '',
    this.vendorOrCustomerName = '',
  });

  final String customerId;
  final String currencyId;
  final DateTime dateStart;
  final DateTime dateExpired;
  final String leadId;
  final String salesId;
  final String paymentTermId;
  final String paymentMethodId;
  final String description;
  final String vendorOrCustomerName;
  final List<SalesOrderLineItem> lineItems;

  double get afterDiscountAmount {
    var total = 0.0;
    for (final item in lineItems) {
      total += item.total;
    }
    return total;
  }

  Map<String, dynamic> toJson() {
    return {
      'CustomerId': customerId,
      'DateStart': dateStart.toUtc().toIso8601String(),
      'DateExpired': dateExpired.toUtc().toIso8601String(),
      'LeadId': _emptyToNull(leadId),
      'SalesId': _emptyToNull(salesId),
      'PaymentTermId': _emptyToNull(paymentTermId),
      'CurrencyId': currencyId,
      'Description': description,
      'Items': [
        for (var index = 0; index < lineItems.length; index++)
          _itemJson(lineItems[index], index),
      ],
    };
  }

  Map<String, dynamic> _itemJson(SalesOrderLineItem item, int sortOrder) {
    final original = item.originalPrice > 0
        ? item.originalPrice
        : item.unitPrice;
    return {
      'Id': '',
      'ItemId': item.itemId,
      ...salesLineQuantityJson(item, emptyUnitAsNull: true),
      'UnitPrice': item.unitPrice,
      'OriginalPrice': original,
      'DiscountValue': item.discountValue,
      'DiscountPercentage': item.discountPercent,
      'TaxId': _emptyToNull(item.taxId),
      'Description': item.description ?? item.name,
      'SortOrder': sortOrder,
      'DimensionsText': item.dimensionsText,
      'AdditionalInfo': item.additionalInfo,
      'RowStatus': 'Added',
    };
  }
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
