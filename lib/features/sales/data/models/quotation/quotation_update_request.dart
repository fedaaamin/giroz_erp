import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_payload.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';

/// Body for `PUT /api/sales/quotations/{id}` — same shape as create.
class QuotationUpdateRequest {
  const QuotationUpdateRequest({
    required this.quotation,
    required this.customerId,
    required this.currencyId,
    required this.dateStart,
    required this.dateExpired,
    required this.lineItems,
    required this.deletedLineItemIds,
    this.leadId = '',
    this.salesId = '',
    this.paymentTermId = '',
    this.description = '',
  });

  final Quotation quotation;
  final String customerId;
  final String currencyId;
  final DateTime dateStart;
  final DateTime dateExpired;
  final String leadId;
  final String salesId;
  final String paymentTermId;
  final String description;
  final List<SalesOrderLineItem> lineItems;
  final List<String> deletedLineItemIds;

  Map<String, dynamic> toJson() {
    var sortOrder = 0;
    return {
      'CustomerId': customerId,
      'DateStart': dateStart.toUtc().toIso8601String(),
      'DateExpired': dateExpired.toUtc().toIso8601String(),
      'LeadId': _emptyToNull(leadId),

      'PaymentTermId': _emptyToNull(paymentTermId),
      'CurrencyId': currencyId,
      'Description': description,
      'Items': [
        for (final item in lineItems)
          _itemJson(
            item,
            sortOrder: sortOrder++,
            rowStatus: item.id.trim().isEmpty ? 'Added' : 'Modified',
          ),
        for (final id in deletedLineItemIds)
          if (id.trim().isNotEmpty) _deletedItemJson(id, sortOrder++),
      ],
    };
  }

  Map<String, dynamic> _itemJson(
    SalesOrderLineItem item, {
    required int sortOrder,
    required String rowStatus,
  }) {
    final original = item.originalPrice > 0
        ? item.originalPrice
        : item.unitPrice;
    return {
      'Id': null,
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
      'RowStatus': rowStatus,
    };
  }

  Map<String, dynamic> _deletedItemJson(String id, int sortOrder) {
    return {
      'Id': id,
      'ItemId': '',
      'UnitMeasureId': null,
      'Quantity': 0,
      'UnitPrice': 0,
      'OriginalPrice': 0,
      'DiscountValue': 0,
      'DiscountPercentage': 0,
      'TaxId': null,
      'Description': '',
      'SortOrder': sortOrder,
      'DimensionsText': '',
      'AdditionalInfo': '',
      'RowStatus': 'Deleted',
    };
  }
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
