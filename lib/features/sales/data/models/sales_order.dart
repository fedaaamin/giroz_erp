import 'package:equatable/equatable.dart';

class SalesOrderLineItem extends Equatable {
  const SalesOrderLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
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
  });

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

  double get lineSubtotal => quantity * unitPrice;
  /// Line discount = per-unit discount × quantity.
  double get discountAmount => discountValue * quantity;
  double get total => lineSubtotal - discountAmount;
  double get taxAmount => total * (taxPercentage / 100);

  SalesOrderLineItem copyWith({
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
    bool clearSku = false,
    bool clearDescription = false,
  }) {
    return SalesOrderLineItem(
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
    );
  }

  @override
  List<Object?> get props => [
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
      ];
}

class SalesOrder extends Equatable {
  const SalesOrder({
    required this.id,
    required this.number,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.orderDate,
    this.quotationNumber,
    this.currency = 'EGP',
    this.salesRep,
    this.paymentTerms,
    this.expectedDelivery,
    this.notes,
    this.lineItems = const [],
    this.primaryContact,
    this.billingAddress,
    this.shippingAddress,
    this.taxPercent = 14,
    this.shippingFee = 0,
  });

  final String id;
  final String number;
  final String customerName;
  final double amount;
  final String status;
  final DateTime orderDate;
  final String? quotationNumber;
  final String currency;
  final String? salesRep;
  final String? paymentTerms;
  final DateTime? expectedDelivery;
  final String? notes;
  final List<SalesOrderLineItem> lineItems;
  final String? primaryContact;
  final String? billingAddress;
  final String? shippingAddress;
  final double taxPercent;
  final double shippingFee;

  int get purchasedUnits =>
      lineItems.fold<int>(0, (sum, e) => sum + e.quantity);

  double get itemsSubtotal {
    if (lineItems.isEmpty) return amount;
    return lineItems.fold<double>(0, (sum, e) => sum + e.total);
  }

  double get taxAmount => itemsSubtotal * (taxPercent / 100);

  double get grandTotal => itemsSubtotal + taxAmount + shippingFee;

  SalesOrder copyWith({
    String? id,
    String? number,
    String? customerName,
    double? amount,
    String? status,
    DateTime? orderDate,
    String? quotationNumber,
    String? currency,
    String? salesRep,
    String? paymentTerms,
    DateTime? expectedDelivery,
    String? notes,
    List<SalesOrderLineItem>? lineItems,
    String? primaryContact,
    String? billingAddress,
    String? shippingAddress,
    double? taxPercent,
    double? shippingFee,
    bool clearQuotation = false,
    bool clearSalesRep = false,
    bool clearPaymentTerms = false,
    bool clearExpectedDelivery = false,
    bool clearNotes = false,
    bool clearPrimaryContact = false,
    bool clearBillingAddress = false,
    bool clearShippingAddress = false,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      number: number ?? this.number,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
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
      billingAddress: clearBillingAddress
          ? null
          : (billingAddress ?? this.billingAddress),
      shippingAddress: clearShippingAddress
          ? null
          : (shippingAddress ?? this.shippingAddress),
      taxPercent: taxPercent ?? this.taxPercent,
      shippingFee: shippingFee ?? this.shippingFee,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        customerName,
        amount,
        status,
        orderDate,
        quotationNumber,
        currency,
        salesRep,
        paymentTerms,
        expectedDelivery,
        notes,
        lineItems,
        primaryContact,
        billingAddress,
        shippingAddress,
        taxPercent,
        shippingFee,
      ];
}
