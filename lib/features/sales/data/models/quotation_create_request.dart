import 'package:giroz_erp/features/sales/data/models/sales_order.dart';

/// Body for `POST /api/quotations/create`.
class QuotationCreateRequest {
  const QuotationCreateRequest({
    required this.customerId,
    required this.currencyId,
    required this.dateStart,
    required this.dateExpired,
    required this.quotationEntityStatusId,
    required this.leadId,
    required this.companyId,
    required this.salesId,
    required this.lineItems,
    this.paymentTermId = '',
    this.paymentMethodId = '',
    this.description = '',
    this.vendorOrCustomerName = '',
    this.isCrm = true,
  });

  final String customerId;
  final String currencyId;
  final DateTime dateStart;
  final DateTime dateExpired;
  final String quotationEntityStatusId;
  final String leadId;
  final String companyId;
  final String salesId;
  final String paymentTermId;
  final String paymentMethodId;
  final String description;
  final String vendorOrCustomerName;
  final bool isCrm;
  final List<SalesOrderLineItem> lineItems;

  double get beforeDiscountAmount {
    var total = 0.0;
    for (final item in lineItems) {
      total += item.lineSubtotal;
    }
    return total;
  }

  double get afterDiscountAmount {
    var total = 0.0;
    for (final item in lineItems) {
      total += item.total;
    }
    return total;
  }

  Map<String, dynamic> toJson() {
    final amount = afterDiscountAmount;
    return {
      'Id': '',
      'NewQuotation': true,
      'Number': '',
      'Description': description,
      'CustomerId': customerId,
      'CurrencyId': currencyId,
      'VendorId': null,
      'Selected': null,
      'DateStart': dateStart.toUtc().toIso8601String(),
      'DateExpired': dateExpired.toUtc().toIso8601String(),
      'PaymentTermId': _emptyToNull(paymentTermId),
      'PaymentMethodId': _emptyToNull(paymentMethodId),
      'BeforeDiscountAmount': beforeDiscountAmount,
      'TaxId': null,
      'BeforeTaxAmount': amount,
      'TaxAmount': 0,
      'DeductionTax': 0,
      'AfterTaxAmount': amount,
      'QuotationEntityStatusId': quotationEntityStatusId,
      'SalesId': _emptyToNull(salesId),
      'LeadId': leadId,
      'CompanyId': companyId,
      'QuotationItems': [
        for (final item in lineItems) _itemJson(item),
      ],
      'DisplayStatus': 'Draft',
      'VendorOrCustomerName': vendorOrCustomerName,
      'IsCRM': isCrm,
    };
  }

  Map<String, dynamic> _itemJson(SalesOrderLineItem item) {
    return {
      'ModalSaveMode': true,
      'Id': '',
      'ItemId': item.itemId,
      'OriginalPrice': item.unitPrice,
      'Description': item.description ?? item.name,
      'UnitMeasureId': _emptyToNull(item.unitMeasureId),
      'TaxId': null,
      'Status': null,
      'LessPrice': false,
      'UnitPrice': item.unitPrice,
      'TotalBeforeDiscount': item.lineSubtotal,
      'Quantity': item.quantity,
      'Total': item.total,
      'TotalWithTax': item.total,
    };
  }
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
