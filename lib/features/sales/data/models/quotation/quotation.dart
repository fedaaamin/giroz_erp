import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_status.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

class Quotation extends Equatable {
  const Quotation({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.expiryDate,
    this.currency = 'EGP',
    this.currencyId,
    this.notes,
    this.associatedBy,
    this.salesId,
    this.leadName,
    this.leadId,
    this.paymentTerm,
    this.paymentTermId,
    this.paymentMethodName,
    this.paymentMethodId,
    this.customerId,
    this.customerPhone,
    this.customerEmail,
    this.billingAddress,
    this.shippingAddress,
    this.subtotal = 0,
    this.taxAmount = 0,
    this.deductionTax = 0,
    this.beforeDiscountAmount = 0,
    this.beforeTaxAmount = 0,
    this.afterTaxAmount = 0,
    this.taxId,
    this.companyId,
    this.quotationEntityStatusId,
    this.selected,
    this.createdByUser,
    this.updatedByUser,
    this.createdAtString,
    this.updatedAtString,
    this.salesOrderId,
    this.salesOrderNumber,
    this.lineItems = const [],
    this.statusInfo,
    this.canConvertToOrder = false,
    this.canConfirm = false,
    this.canEdit = false,
    this.canDelete = false,
    this.canDownloadPdf = false,
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final DateTime createdAt;
  final DateTime? expiryDate;
  final String currency;
  final String? currencyId;
  final String? notes;
  final String? associatedBy;
  final String? salesId;
  final String? leadName;
  final String? leadId;
  final String? paymentTerm;
  final String? paymentTermId;
  final String? paymentMethodName;
  final String? paymentMethodId;
  final String? customerId;
  final String? customerPhone;
  final String? customerEmail;
  final String? billingAddress;
  final String? shippingAddress;
  final double subtotal;
  final double taxAmount;
  final double deductionTax;
  final double beforeDiscountAmount;
  final double beforeTaxAmount;
  final double afterTaxAmount;
  final String? taxId;
  final String? companyId;
  final String? quotationEntityStatusId;
  final String? selected;
  final String? createdByUser;
  final String? updatedByUser;
  final String? createdAtString;
  final String? updatedAtString;
  final String? salesOrderId;
  final String? salesOrderNumber;
  final List<SalesOrderLineItem> lineItems;
  final QuotationStatus? statusInfo;
  final bool canConvertToOrder;
  final bool canConfirm;
  final bool canEdit;
  final bool canDelete;
  final bool canDownloadPdf;

  double get itemsTotal =>
      lineItems.fold<double>(0, (sum, item) => sum + item.displayTotal);

  static String? _optionalText(Object? raw) {
    final text = jsonText(raw);
    return text.isEmpty ? null : text;
  }

  static List<SalesOrderLineItem> _parseLineItems(Map<String, dynamic> json) {
    final lineItems = jsonMaps(jsonAt(json, 'LineItems'));
    if (lineItems.isNotEmpty) {
      return [for (final row in lineItems) SalesOrderLineItem.fromJson(row)];
    }
    final quotationItems = jsonMaps(jsonAt(json, 'QuotationItems'));
    return [for (final row in quotationItems) SalesOrderLineItem.fromJson(row)];
  }

  factory Quotation.fromJson(Map<String, dynamic> json) {
    final statusMap = jsonMap(jsonAt(json, 'Status'));
    final statusInfo = statusMap == null
        ? null
        : QuotationStatus.fromJson(statusMap);
    final currencyCode = jsonText(jsonAt(json, 'CurrencyCode'));
    final customerMap = jsonMap(jsonAt(json, 'Customer'));
    final customerName = customerMap != null
        ? jsonText(jsonAt(customerMap, 'Name'))
        : jsonText(jsonAt(json, 'CustomerName'));
    final notes = jsonText(jsonAt(json, 'Notes'));
    final description = jsonText(jsonAt(json, 'Description'));
    final salesPersonMap = jsonMap(jsonAt(json, 'SalesPerson'));
    final salesPerson = () {
      final name = jsonText(jsonAt(json, 'SalesPersonName'));
      if (name.isNotEmpty) return name;
      if (salesPersonMap == null) return '';
      return jsonText(jsonAt(salesPersonMap, 'Name'));
    }();
    final paymentTermName = jsonText(jsonAt(json, 'PaymentTermName'));
    final paymentMethodName = jsonText(jsonAt(json, 'PaymentMethodName'));
    final actions = jsonMap(jsonAt(json, 'AvailableActions'));
    final statusId =
        _optionalText(jsonAt(json, 'QuotationEntityStatusId')) ??
        statusInfo?.id;

    return Quotation(
      id: jsonText(jsonAt(json, 'Id')),
      number: () {
        final quotationNumber = jsonText(jsonAt(json, 'QuotationNumber'));
        if (quotationNumber.isNotEmpty) return quotationNumber;
        return jsonText(jsonAt(json, 'Number'));
      }(),
      customerName: customerName,
      amount: jsonNumber(jsonAt(json, 'TotalAmount')) > 0
          ? jsonNumber(jsonAt(json, 'TotalAmount'))
          : jsonNumber(jsonAt(json, 'AfterTaxAmount')),
      status: statusInfo?.label ?? '',
      createdAt:
          jsonDate(jsonAt(json, 'QuotationDate')) ??
          jsonDate(jsonAt(json, 'DateStart')) ??
          DateTime.now(),
      expiryDate:
          jsonDate(jsonAt(json, 'ExpiryDate')) ??
          jsonDate(jsonAt(json, 'DateExpired')),
      currency: currencyCode.isEmpty ? 'EGP' : currencyCode,
      currencyId: _optionalText(jsonAt(json, 'CurrencyId')),
      notes: notes.isNotEmpty
          ? notes
          : (description.isEmpty ? null : description),
      associatedBy: salesPerson.isEmpty ? null : salesPerson,
      salesId: _optionalText(jsonAt(json, 'SalesId')) ??
          _optionalText(jsonAt(json, 'SalesPersonId')) ??
          (salesPersonMap == null
              ? null
              : _optionalText(jsonAt(salesPersonMap, 'Id'))),
      leadId: _optionalText(jsonAt(json, 'LeadId')),
      paymentTerm: paymentTermName.isEmpty ? null : paymentTermName,
      paymentTermId: _optionalText(jsonAt(json, 'PaymentTermId')),
      paymentMethodName: paymentMethodName.isEmpty ? null : paymentMethodName,
      paymentMethodId: _optionalText(jsonAt(json, 'PaymentMethodId')),
      customerId: customerMap == null
          ? _optionalText(jsonAt(json, 'CustomerId'))
          : _optionalText(jsonAt(customerMap, 'Id')),
      customerPhone: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'Phone')),
      customerEmail: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'Email')),
      billingAddress: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'BillingAddress')),
      shippingAddress: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'ShippingAddress')),
      subtotal: jsonNumber(jsonAt(json, 'Subtotal')),
      taxAmount: jsonNumber(jsonAt(json, 'TaxAmount')),
      deductionTax: jsonAt(json, 'DeductionTaxAmount') != null
          ? jsonNumber(jsonAt(json, 'DeductionTaxAmount'))
          : jsonNumber(jsonAt(json, 'DeductionTax')),
      beforeDiscountAmount: jsonNumber(jsonAt(json, 'BeforeDiscountAmount')),
      beforeTaxAmount: jsonNumber(jsonAt(json, 'BeforeTaxAmount')),
      afterTaxAmount: jsonNumber(jsonAt(json, 'AfterTaxAmount')),
      taxId: _optionalText(jsonAt(json, 'TaxId')),
      companyId: _optionalText(jsonAt(json, 'CompanyId')),
      quotationEntityStatusId: statusId,
      selected: _optionalText(jsonAt(json, 'Selected')),
      createdByUser: _optionalText(jsonAt(json, 'CreatedByUser')),
      updatedByUser: _optionalText(jsonAt(json, 'UpdatedByUser')),
      createdAtString: _optionalText(jsonAt(json, 'CreatedAtString')),
      updatedAtString: _optionalText(jsonAt(json, 'UpdatedAtString')),
      salesOrderId: _optionalText(jsonAt(json, 'SalesOrderId')),
      salesOrderNumber: _optionalText(jsonAt(json, 'SalesOrderNumber')),
      lineItems: _parseLineItems(json),
      statusInfo: statusInfo,
      canConvertToOrder: actions != null
          ? jsonFlag(jsonAt(actions, 'CanConvertToOrder'))
          : jsonFlag(jsonAt(json, 'CanConvertToOrder')),
      canConfirm: actions != null
          ? jsonFlag(jsonAt(actions, 'CanConfirm'))
          : jsonFlag(jsonAt(json, 'CanConfirm')),
      canEdit: actions != null && jsonFlag(jsonAt(actions, 'CanEdit')),
      canDelete: actions != null && jsonFlag(jsonAt(actions, 'CanDelete')),
      canDownloadPdf:
          actions != null && jsonFlag(jsonAt(actions, 'CanDownloadPdf')),
    );
  }

  Quotation copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    DateTime? createdAt,
    DateTime? expiryDate,
    String? currency,
    String? currencyId,
    String? notes,
    String? associatedBy,
    String? salesId,
    String? leadName,
    String? leadId,
    String? paymentTerm,
    String? paymentTermId,
    String? paymentMethodName,
    String? paymentMethodId,
    String? customerId,
    String? customerPhone,
    String? customerEmail,
    String? billingAddress,
    String? shippingAddress,
    double? subtotal,
    double? taxAmount,
    double? deductionTax,
    double? beforeDiscountAmount,
    double? beforeTaxAmount,
    double? afterTaxAmount,
    String? taxId,
    String? companyId,
    String? quotationEntityStatusId,
    String? selected,
    String? createdByUser,
    String? updatedByUser,
    String? createdAtString,
    String? updatedAtString,
    String? salesOrderId,
    String? salesOrderNumber,
    List<SalesOrderLineItem>? lineItems,
    QuotationStatus? statusInfo,
    bool? canConvertToOrder,
    bool? canConfirm,
    bool? canEdit,
    bool? canDelete,
    bool? canDownloadPdf,
    bool clearExpiryDate = false,
    bool clearNotes = false,
    bool clearAssociatedBy = false,
    bool clearSalesId = false,
    bool clearLeadName = false,
    bool clearLeadId = false,
    bool clearPaymentTerm = false,
    bool clearPaymentTermId = false,
    bool clearPaymentMethodName = false,
    bool clearPaymentMethodId = false,
    bool clearCustomerId = false,
    bool clearCustomerPhone = false,
    bool clearCustomerEmail = false,
    bool clearBillingAddress = false,
    bool clearShippingAddress = false,
    bool clearSalesOrderId = false,
    bool clearSalesOrderNumber = false,
    bool clearCurrencyId = false,
    bool clearTaxId = false,
    bool clearCompanyId = false,
  }) {
    return Quotation(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      currency: currency ?? this.currency,
      currencyId: clearCurrencyId ? null : (currencyId ?? this.currencyId),
      notes: clearNotes ? null : (notes ?? this.notes),
      associatedBy: clearAssociatedBy
          ? null
          : (associatedBy ?? this.associatedBy),
      salesId: clearSalesId ? null : (salesId ?? this.salesId),
      leadName: clearLeadName ? null : (leadName ?? this.leadName),
      leadId: clearLeadId ? null : (leadId ?? this.leadId),
      paymentTerm: clearPaymentTerm ? null : (paymentTerm ?? this.paymentTerm),
      paymentTermId: clearPaymentTermId
          ? null
          : (paymentTermId ?? this.paymentTermId),
      paymentMethodName: clearPaymentMethodName
          ? null
          : (paymentMethodName ?? this.paymentMethodName),
      paymentMethodId: clearPaymentMethodId
          ? null
          : (paymentMethodId ?? this.paymentMethodId),
      customerId: clearCustomerId ? null : (customerId ?? this.customerId),
      customerPhone: clearCustomerPhone
          ? null
          : (customerPhone ?? this.customerPhone),
      customerEmail: clearCustomerEmail
          ? null
          : (customerEmail ?? this.customerEmail),
      billingAddress: clearBillingAddress
          ? null
          : (billingAddress ?? this.billingAddress),
      shippingAddress: clearShippingAddress
          ? null
          : (shippingAddress ?? this.shippingAddress),
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      deductionTax: deductionTax ?? this.deductionTax,
      beforeDiscountAmount: beforeDiscountAmount ?? this.beforeDiscountAmount,
      beforeTaxAmount: beforeTaxAmount ?? this.beforeTaxAmount,
      afterTaxAmount: afterTaxAmount ?? this.afterTaxAmount,
      taxId: clearTaxId ? null : (taxId ?? this.taxId),
      companyId: clearCompanyId ? null : (companyId ?? this.companyId),
      quotationEntityStatusId:
          quotationEntityStatusId ?? this.quotationEntityStatusId,
      selected: selected ?? this.selected,
      createdByUser: createdByUser ?? this.createdByUser,
      updatedByUser: updatedByUser ?? this.updatedByUser,
      createdAtString: createdAtString ?? this.createdAtString,
      updatedAtString: updatedAtString ?? this.updatedAtString,
      salesOrderId: clearSalesOrderId
          ? null
          : (salesOrderId ?? this.salesOrderId),
      salesOrderNumber: clearSalesOrderNumber
          ? null
          : (salesOrderNumber ?? this.salesOrderNumber),
      lineItems: lineItems ?? this.lineItems,
      statusInfo: statusInfo ?? this.statusInfo,
      canConvertToOrder: canConvertToOrder ?? this.canConvertToOrder,
      canConfirm: canConfirm ?? this.canConfirm,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
      canDownloadPdf: canDownloadPdf ?? this.canDownloadPdf,
    );
  }

  @override
  List<Object?> get props => [
    id,
    number,
    customerName,
    amount,
    status,
    createdAt,
    expiryDate,
    currency,
    currencyId,
    notes,
    associatedBy,
    salesId,
    leadName,
    leadId,
    paymentTerm,
    paymentTermId,
    paymentMethodName,
    paymentMethodId,
    customerId,
    customerPhone,
    customerEmail,
    billingAddress,
    shippingAddress,
    subtotal,
    taxAmount,
    deductionTax,
    beforeDiscountAmount,
    beforeTaxAmount,
    afterTaxAmount,
    taxId,
    companyId,
    quotationEntityStatusId,
    selected,
    createdByUser,
    updatedByUser,
    createdAtString,
    updatedAtString,
    salesOrderId,
    salesOrderNumber,
    lineItems,
    statusInfo,
    canConvertToOrder,
    canConfirm,
    canEdit,
    canDelete,
    canDownloadPdf,
  ];
}
