import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class SalesOrderLineItem extends Equatable {
  const SalesOrderLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.id = '',
    this.sku,
    this.description,
    this.unit = 'pcs',
    this.discountPercent = 0,
    this.discountValue = 0,
    this.itemId = '',
    this.unitMeasureId = '',
    this.taxId = '',
    this.lessPrice = false,
    this.originalPrice = 0,
    this.dimensionsText = '',
    this.taxPercentage = 0,
    this.deductionPercentage = 0,
    this.apiSubtotal = 0,
    this.subtotalBeforeDiscount = 0,
    this.subtotalAfterDiscount = 0,
    this.apiTaxAmount = 0,
    this.deductionTaxAmount = 0,
    this.apiTotalAmount = 0,
    this.sortOrder = 0,
    this.additionalInfo = '',
  });

  final String id;
  final String name;
  final String? sku;
  final String? description;
  final int quantity;
  final String unit;
  final double unitPrice;
  /// Discount % of [unitPrice].
  final double discountPercent;
  /// Discount amount **per unit** (not line total).
  final double discountValue;
  final String itemId;
  final String unitMeasureId;
  final String taxId;
  final bool lessPrice;
  final double originalPrice;
  final String dimensionsText;
  final double taxPercentage;
  final double deductionPercentage;
  final double apiSubtotal;
  final double subtotalBeforeDiscount;
  final double subtotalAfterDiscount;
  final double apiTaxAmount;
  final double deductionTaxAmount;
  final double apiTotalAmount;
  final int sortOrder;
  final String additionalInfo;

  factory SalesOrderLineItem.fromJson(Map<String, dynamic> json) {
    final notes = jsonText(jsonAt(json, 'Notes'));
    final descriptionText = jsonText(jsonAt(json, 'Description'));
    final displayName = jsonText(jsonAt(json, 'ItemDisplayName'));
    final itemNumber = jsonText(jsonAt(json, 'ItemNumber'));
    final unitName = jsonText(jsonAt(json, 'UnitMeasureName'));
    final additionalInfo = jsonText(jsonAt(json, 'AdditionalInfo'));
    final resolvedDescription =
        notes.isNotEmpty ? notes : descriptionText;
    final lineId = jsonText(jsonAt(json, 'Id'));
    final quotationItemId = jsonText(jsonAt(json, 'QuotationItemId'));
    return SalesOrderLineItem(
      id: lineId.isNotEmpty
          ? lineId
          : (quotationItemId.isNotEmpty
              ? quotationItemId
              : jsonText(jsonAt(json, 'LineItemId'))),
      name: displayName.isNotEmpty
          ? displayName
          : (descriptionText.isNotEmpty ? descriptionText : notes),
      sku: itemNumber.isEmpty ? null : itemNumber,
      description: resolvedDescription.isEmpty ? null : resolvedDescription,
      quantity: jsonInt(jsonAt(json, 'Quantity')),
      unit: unitName.isEmpty ? 'pcs' : unitName,
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      discountPercent: jsonNumber(jsonAt(json, 'DiscountPercentage')),
      discountValue: jsonNumber(jsonAt(json, 'DiscountValue')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      unitMeasureId: _unitMeasureIdFrom(json),
      taxId: _taxIdFrom(json),
      lessPrice: jsonFlag(jsonAt(json, 'LessPrice')),
      originalPrice: jsonNumber(jsonAt(json, 'OriginalPrice')),
      dimensionsText: jsonText(jsonAt(json, 'DimensionsText')),
      taxPercentage: jsonNumber(jsonAt(json, 'TaxPercentage')),
      deductionPercentage: jsonNumber(jsonAt(json, 'DeductionPercentage')),
      apiSubtotal: jsonNumber(jsonAt(json, 'Subtotal')),
      subtotalBeforeDiscount: jsonNumber(
        jsonAt(json, 'SubtotalBeforeDiscount'),
      ),
      subtotalAfterDiscount: jsonNumber(
        jsonAt(json, 'SubtotalAfterDiscount'),
      ),
      apiTaxAmount: jsonNumber(jsonAt(json, 'TaxAmount')),
      deductionTaxAmount: jsonNumber(jsonAt(json, 'DeductionTaxAmount')),
      apiTotalAmount: jsonNumber(jsonAt(json, 'TotalAmount')),
      sortOrder: jsonInt(jsonAt(json, 'SortOrder')),
      additionalInfo: additionalInfo,
    );
  }

  static String _taxIdFrom(Map<String, dynamic> json) {
    final direct = jsonText(jsonAt(json, 'TaxId'));
    if (direct.isNotEmpty) return direct;
    final tax = jsonMap(jsonAt(json, 'Tax'));
    if (tax == null) return '';
    return jsonText(jsonAt(tax, 'Id'));
  }

  static String _unitMeasureIdFrom(Map<String, dynamic> json) {
    final direct = jsonText(jsonAt(json, 'UnitMeasureId'));
    if (direct.isNotEmpty) return direct;
    final alt = jsonText(jsonAt(json, 'UnitOfMeasureId'));
    if (alt.isNotEmpty) return alt;
    final nested = jsonMap(jsonAt(json, 'UnitMeasure'));
    if (nested == null) return '';
    return jsonText(jsonAt(nested, 'Id'));
  }

  double get lineSubtotal => quantity * unitPrice;
  /// Line discount = per-unit discount × quantity.
  double get discountAmount => discountValue * quantity;
  double get total => lineSubtotal - discountAmount;
  double get taxAmount => total * (taxPercentage / 100);
  double get calculatedDeductionTax => total * (deductionPercentage / 100);
  double get displaySubtotal => apiSubtotal != 0 ? apiSubtotal : lineSubtotal;
  double get displayTaxAmount => apiTaxAmount != 0 ? apiTaxAmount : taxAmount;
  double get displayDeductionTax =>
      deductionTaxAmount != 0 ? deductionTaxAmount : calculatedDeductionTax;
  double get displayTotal {
    if (apiTotalAmount != 0) return apiTotalAmount;
    if (subtotalAfterDiscount != 0 || apiTaxAmount != 0) {
      return subtotalAfterDiscount + apiTaxAmount - deductionTaxAmount;
    }
    return total;
  }

  SalesOrderLineItem copyWith({
    String? id,
    String? name,
    String? sku,
    String? description,
    int? quantity,
    String? unit,
    double? unitPrice,
    double? discountPercent,
    double? discountValue,
    String? itemId,
    String? unitMeasureId,
    String? taxId,
    bool? lessPrice,
    double? originalPrice,
    String? dimensionsText,
    double? taxPercentage,
    double? deductionPercentage,
    double? apiSubtotal,
    double? subtotalBeforeDiscount,
    double? subtotalAfterDiscount,
    double? apiTaxAmount,
    double? deductionTaxAmount,
    double? apiTotalAmount,
    int? sortOrder,
    String? additionalInfo,
    bool clearSku = false,
    bool clearDescription = false,
  }) {
    return SalesOrderLineItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: clearSku ? null : (sku ?? this.sku),
      description: clearDescription ? null : (description ?? this.description),
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      discountPercent: discountPercent ?? this.discountPercent,
      discountValue: discountValue ?? this.discountValue,
      itemId: itemId ?? this.itemId,
      unitMeasureId: unitMeasureId ?? this.unitMeasureId,
      taxId: taxId ?? this.taxId,
      lessPrice: lessPrice ?? this.lessPrice,
      originalPrice: originalPrice ?? this.originalPrice,
      dimensionsText: dimensionsText ?? this.dimensionsText,
      taxPercentage: taxPercentage ?? this.taxPercentage,
      deductionPercentage: deductionPercentage ?? this.deductionPercentage,
      apiSubtotal: apiSubtotal ?? this.apiSubtotal,
      subtotalBeforeDiscount:
          subtotalBeforeDiscount ?? this.subtotalBeforeDiscount,
      subtotalAfterDiscount:
          subtotalAfterDiscount ?? this.subtotalAfterDiscount,
      apiTaxAmount: apiTaxAmount ?? this.apiTaxAmount,
      deductionTaxAmount: deductionTaxAmount ?? this.deductionTaxAmount,
      apiTotalAmount: apiTotalAmount ?? this.apiTotalAmount,
      sortOrder: sortOrder ?? this.sortOrder,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        sku,
        description,
        quantity,
        unit,
        unitPrice,
        discountPercent,
        discountValue,
        itemId,
        unitMeasureId,
        taxId,
        lessPrice,
        originalPrice,
        dimensionsText,
        taxPercentage,
        deductionPercentage,
        apiSubtotal,
        subtotalBeforeDiscount,
        subtotalAfterDiscount,
        apiTaxAmount,
        deductionTaxAmount,
        apiTotalAmount,
        sortOrder,
        additionalInfo,
      ];
}

class SalesOrder extends Equatable {
  const SalesOrder({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    this.statusSeverity = '',
    required this.orderDate,
    this.quotationNumber,
    this.currency = 'EGP',
    this.salesRep,
    this.paymentTerms,
    this.expectedDelivery,
    this.notes,
    this.lineItems = const [],
    this.primaryContact,
    this.customerEmail,
    this.customerId,
    this.currencyId,
    this.paymentTermId,
    this.salesPersonId,
    this.billingAddress,
    this.shippingAddress,
    this.subtotal = 0,
    this.taxAmountValue = 0,
    this.deductionTax = 0,
    this.taxPercent = 14,
    this.shippingFee = 0,
    this.canConfirm = false,
    this.canCancel = false,
    this.canCreateDelivery = false,
    this.canDownloadPdf = false,
    this.canDelete = false,
    this.canEdit = false,
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final String statusSeverity;
  final DateTime orderDate;
  final String? quotationNumber;
  final String currency;
  final String? salesRep;
  final String? paymentTerms;
  final DateTime? expectedDelivery;
  final String? notes;
  final List<SalesOrderLineItem> lineItems;
  final String? primaryContact;
  final String? customerEmail;
  final String? customerId;
  final String? currencyId;
  final String? paymentTermId;
  final String? salesPersonId;
  final String? billingAddress;
  final String? shippingAddress;
  final double subtotal;
  final double taxAmountValue;
  final double deductionTax;
  final double taxPercent;
  final double shippingFee;
  final bool canConfirm;
  final bool canCancel;
  final bool canCreateDelivery;
  final bool canDownloadPdf;
  final bool canDelete;
  final bool canEdit;

  int get purchasedUnits =>
      lineItems.fold<int>(0, (sum, e) => sum + e.quantity);

  double get itemsSubtotal {
    if (subtotal > 0) return subtotal;
    if (lineItems.isEmpty) return amount;
    return lineItems.fold<double>(0, (sum, e) => sum + e.displayTotal);
  }

  double get taxAmount => taxAmountValue;

  double get grandTotal {
    if (amount > 0) return amount;
    return itemsSubtotal + taxAmount + shippingFee;
  }

  static String? _optionalText(Object? raw) {
    final text = jsonText(raw);
    return text.isEmpty ? null : text;
  }

  static List<SalesOrderLineItem> _parseOrderItems(Map<String, dynamic> json) {
    final lineItems = jsonMaps(jsonAt(json, 'LineItems'));
    final rows =
        lineItems.isNotEmpty ? lineItems : jsonMaps(jsonAt(json, 'Items'));
    return [for (final row in rows) SalesOrderLineItem.fromJson(row)];
  }

  static String? _firstText(List<Object?> values) {
    for (final value in values) {
      final text = _optionalText(value);
      if (text != null) return text;
    }
    return null;
  }

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    final statusMap = jsonMap(jsonAt(json, 'Status'));
    final statusLabel = statusMap == null
        ? jsonText(jsonAt(json, 'Status'))
        : jsonText(jsonAt(statusMap, 'Label'));
    final customerMap = jsonMap(jsonAt(json, 'Customer'));
    final customerName = customerMap != null
        ? jsonText(jsonAt(customerMap, 'Name'))
        : jsonText(jsonAt(json, 'CustomerName'));
    final currencyCode = jsonText(jsonAt(json, 'CurrencyCode'));
    final notes = jsonText(jsonAt(json, 'Notes'));
    final salesPersonMap = jsonMap(jsonAt(json, 'SalesPerson'));
    final salesPersonName = _firstText([
      jsonAt(json, 'SalesPersonName'),
      if (salesPersonMap != null) jsonAt(salesPersonMap, 'Name'),
      if (salesPersonMap != null) jsonAt(salesPersonMap, 'DisplayName'),
    ]);
    final quotationRef = jsonText(jsonAt(json, 'QuotationReference'));
    final actions = jsonMap(jsonAt(json, 'AvailableActions'));
    final subtotal = jsonNumber(jsonAt(json, 'Subtotal'));
    final taxAmount = jsonNumber(jsonAt(json, 'TaxAmount'));
    final totalAmount = jsonNumber(jsonAt(json, 'TotalAmount'));

    return SalesOrder(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'OrderNumber')),
      customerName: customerName,
      amount: totalAmount,
      status: statusLabel,
      statusSeverity: statusMap == null
          ? ''
          : jsonText(jsonAt(statusMap, 'Severity')),
      orderDate: jsonDate(jsonAt(json, 'OrderDate')) ?? DateTime.now(),
      quotationNumber: quotationRef.isEmpty ? null : quotationRef,
      currency: currencyCode.isEmpty ? 'EGP' : currencyCode,
      salesRep: salesPersonName,
      paymentTerms: () {
        final term = jsonText(jsonAt(json, 'PaymentTermName'));
        return term.isEmpty ? null : term;
      }(),
      expectedDelivery: jsonDate(jsonAt(json, 'ExpectedDeliveryDate')),
      notes: notes.isEmpty ? null : notes,
      lineItems: _parseOrderItems(json),
      primaryContact: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'Phone')),
      customerEmail: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'Email')),
      customerId: _firstText([
        if (customerMap != null) jsonAt(customerMap, 'Id'),
        jsonAt(json, 'CustomerId'),
      ]),
      currencyId: _optionalText(jsonAt(json, 'CurrencyId')),
      paymentTermId: _optionalText(jsonAt(json, 'PaymentTermId')),
      salesPersonId: _firstText([
        jsonAt(json, 'SalesPersonId'),
        jsonAt(json, 'SalesUserId'),
        if (salesPersonMap != null) jsonAt(salesPersonMap, 'Id'),
        if (salesPersonMap != null) jsonAt(salesPersonMap, 'UserId'),
      ]),
      billingAddress: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'BillingAddress')),
      shippingAddress: customerMap == null
          ? null
          : _optionalText(jsonAt(customerMap, 'ShippingAddress')),
      subtotal: subtotal,
      taxAmountValue: taxAmount,
      deductionTax: jsonNumber(jsonAt(json, 'DeductionTaxAmount')),
      taxPercent: subtotal > 0 && taxAmount > 0
          ? (taxAmount / subtotal) * 100
          : 14,
      canConfirm: _orderFlag(json, actions, 'CanConfirm'),
      canCancel: _orderFlag(json, actions, 'CanCancel'),
      canCreateDelivery: _orderFlag(json, actions, 'CanCreateDelivery'),
      canDownloadPdf: _orderFlag(json, actions, 'CanDownloadPdf'),
      canDelete: actions != null && jsonFlag(jsonAt(actions, 'CanDelete')),
      canEdit: actions != null && jsonFlag(jsonAt(actions, 'CanEdit')),
    );
  }

  SalesOrder copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    String? statusSeverity,
    DateTime? orderDate,
    String? quotationNumber,
    String? currency,
    String? salesRep,
    String? paymentTerms,
    DateTime? expectedDelivery,
    String? notes,
    List<SalesOrderLineItem>? lineItems,
    String? primaryContact,
    String? customerEmail,
    String? customerId,
    String? currencyId,
    String? paymentTermId,
    String? salesPersonId,
    String? billingAddress,
    String? shippingAddress,
    double? subtotal,
    double? taxAmountValue,
    double? deductionTax,
    double? taxPercent,
    double? shippingFee,
    bool? canConfirm,
    bool? canCancel,
    bool? canCreateDelivery,
    bool? canDownloadPdf,
    bool? canDelete,
    bool? canEdit,
    bool clearQuotation = false,
    bool clearSalesRep = false,
    bool clearPaymentTerms = false,
    bool clearExpectedDelivery = false,
    bool clearNotes = false,
    bool clearPrimaryContact = false,
    bool clearCustomerEmail = false,
    bool clearCustomerId = false,
    bool clearBillingAddress = false,
    bool clearShippingAddress = false,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      statusSeverity: statusSeverity ?? this.statusSeverity,
      orderDate: orderDate ?? this.orderDate,
      quotationNumber:
          clearQuotation ? null : (quotationNumber ?? this.quotationNumber),
      currency: currency ?? this.currency,
      salesRep: clearSalesRep ? null : (salesRep ?? this.salesRep),
      paymentTerms:
          clearPaymentTerms ? null : (paymentTerms ?? this.paymentTerms),
      expectedDelivery: clearExpectedDelivery
          ? null
          : (expectedDelivery ?? this.expectedDelivery),
      notes: clearNotes ? null : (notes ?? this.notes),
      lineItems: lineItems ?? this.lineItems,
      primaryContact: clearPrimaryContact
          ? null
          : (primaryContact ?? this.primaryContact),
      customerEmail: clearCustomerEmail
          ? null
          : (customerEmail ?? this.customerEmail),
      customerId: clearCustomerId ? null : (customerId ?? this.customerId),
      currencyId: currencyId ?? this.currencyId,
      paymentTermId: paymentTermId ?? this.paymentTermId,
      salesPersonId: salesPersonId ?? this.salesPersonId,
      billingAddress: clearBillingAddress
          ? null
          : (billingAddress ?? this.billingAddress),
      shippingAddress: clearShippingAddress
          ? null
          : (shippingAddress ?? this.shippingAddress),
      subtotal: subtotal ?? this.subtotal,
      taxAmountValue: taxAmountValue ?? this.taxAmountValue,
      deductionTax: deductionTax ?? this.deductionTax,
      taxPercent: taxPercent ?? this.taxPercent,
      shippingFee: shippingFee ?? this.shippingFee,
      canConfirm: canConfirm ?? this.canConfirm,
      canCancel: canCancel ?? this.canCancel,
      canCreateDelivery: canCreateDelivery ?? this.canCreateDelivery,
      canDownloadPdf: canDownloadPdf ?? this.canDownloadPdf,
      canDelete: canDelete ?? this.canDelete,
      canEdit: canEdit ?? this.canEdit,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        customerName,
        amount,
        status,
        statusSeverity,
        orderDate,
        quotationNumber,
        currency,
        salesRep,
        paymentTerms,
        expectedDelivery,
        notes,
        lineItems,
        primaryContact,
        customerEmail,
        customerId,
        currencyId,
        paymentTermId,
        salesPersonId,
        billingAddress,
        shippingAddress,
        subtotal,
        taxAmountValue,
        deductionTax,
        taxPercent,
        shippingFee,
        canConfirm,
        canCancel,
        canCreateDelivery,
        canDownloadPdf,
        canDelete,
        canEdit,
      ];
}

bool _orderFlag(
  Map<String, dynamic> json,
  Map<String, dynamic>? actions,
  String key,
) {
  final root = jsonAt(json, key);
  if (root != null) return jsonFlag(root);
  if (actions == null) return false;
  return jsonFlag(jsonAt(actions, key));
}
