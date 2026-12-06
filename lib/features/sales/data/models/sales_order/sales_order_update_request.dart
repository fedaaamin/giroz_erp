import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_payload.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';

/// Body for `PUT /api/sales/orders/{id}`.
class SalesOrderUpdateRequest {
  const SalesOrderUpdateRequest(this.order);

  final SalesOrder order;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'CustomerId': order.customerId ?? '',
      'QuotationNumber': order.quotationNumber ?? '',
      if ((order.quotationId?.trim() ?? '').isNotEmpty)
        'QuotationId': order.quotationId!.trim(),
      'OrderDate': order.orderDate.toUtc().toIso8601String(),
      'ExpectedDeliveryDate': order.expectedDelivery?.toUtc().toIso8601String(),
      'CurrencyId': order.currencyId ?? '',
      'PaymentTermId': order.paymentTermId ?? '',
      'Notes': order.notes ?? '',
      'Items': [for (final item in order.lineItems) _itemJson(item)],
    };
    final salesPersonId = order.salesPersonId?.trim() ?? '';
    if (salesPersonId.isNotEmpty) body['SalesPersonId'] = salesPersonId;
    return body;
  }

  Map<String, dynamic> _itemJson(SalesOrderLineItem item) {
    return {
      'ItemId': item.itemId,
      ...salesLineQuantityJson(item),
      'UnitPrice': item.unitPrice,
      'TaxId': item.taxId.trim(),
      'DiscountPercentage': item.discountPercent,
      'DimensionsText': item.dimensionsText,
      'AdditionalInfo': item.additionalInfo,
    };
  }
}
