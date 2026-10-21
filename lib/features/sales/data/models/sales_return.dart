import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_status.dart';

class ReturnLineItem extends Equatable {
  const ReturnLineItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.id = '',
    this.itemId = '',
    this.sku,
    this.unit = '',
    this.deliveredQuantity = 0,
    this.lineTotal,
    this.issueNote,
  });

  final String id;
  final String itemId;
  final String name;
  final String? sku;
  final double quantity;
  final double deliveredQuantity;
  final String unit;
  final double unitPrice;
  final double? lineTotal;
  final String? issueNote;

  double get total => lineTotal ?? 0;

  @override
  List<Object?> get props => [
    id,
    itemId,
    name,
    sku,
    quantity,
    deliveredQuantity,
    unit,
    unitPrice,
    lineTotal,
    issueNote,
  ];
}

class SalesReturn extends Equatable {
  const SalesReturn({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.returnDate,
    this.deliveryNumber = '',
    this.statusInfo,
    this.reason,
    this.refundMethod,
    this.warehouse,
    this.approvedBy,
    this.phone,
    this.email,
    this.billingAddress,
    this.shippingAddress,
    this.associatedBy,
    this.pickupAddress,
    this.notes,
    this.canConfirm = false,
    this.canReceive = false,
    this.canCancel = false,
    this.canDelete = false,
    this.canEditItems = false,
    this.createdAt,
    this.lineItems = const [],
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final double amount;
  final String status;
  final DateTime returnDate;
  final String deliveryNumber;
  final QuotationStatus? statusInfo;
  final String? reason;
  final String? refundMethod;
  final String? warehouse;
  final String? approvedBy;
  final String? phone;
  final String? email;
  final String? billingAddress;
  final String? shippingAddress;
  final String? associatedBy;
  final String? pickupAddress;
  final String? notes;
  final bool canConfirm;
  final bool canReceive;
  final bool canCancel;
  final bool canDelete;
  final bool canEditItems;
  final DateTime? createdAt;
  final List<ReturnLineItem> lineItems;

  factory SalesReturn.fromJson(Map<String, dynamic> json) {
    final statusInfo = _returnStatus(jsonMap(jsonAt(json, 'Status')));
    final customer = jsonMap(jsonAt(json, 'Customer'));
    final actions = jsonMap(jsonAt(json, 'AvailableActions'));
    return SalesReturn(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'ReturnNumber')),
      orderNumber: jsonText(jsonAt(json, 'SalesOrderNumber')),
      deliveryNumber: jsonText(jsonAt(json, 'DeliveryNumber')),
      customerName: _returnCustomerName(json, customer),
      phone: _returnCustomerText(customer, 'Phone'),
      email: _returnCustomerText(customer, 'Email'),
      billingAddress: _returnCustomerText(customer, 'BillingAddress'),
      shippingAddress: _returnCustomerText(customer, 'ShippingAddress'),
      amount: jsonNumber(jsonAt(json, 'TotalAmount')),
      status: statusInfo?.label ?? '',
      statusInfo: statusInfo,
      returnDate: jsonDate(jsonAt(json, 'RequestDate')) ?? DateTime.now(),
      reason: _blankToNull(jsonText(jsonAt(json, 'Reason'))),
      notes: _blankToNull(jsonText(jsonAt(json, 'Notes'))),
      associatedBy: _blankToNull(jsonText(jsonAt(json, 'AssociatedBy'))),
      lineItems: [
        for (final row in jsonMaps(jsonAt(json, 'LineItems')))
          returnLineItemFromJson(row),
      ],
      canConfirm: _actionFlag(actions, 'CanConfirm'),
      canReceive: _actionFlag(actions, 'CanReceive'),
      canCancel: _actionFlag(actions, 'CanCancel'),
      canDelete: _actionFlag(actions, 'CanDelete'),
      canEditItems: _canEditItems(json, actions),
    );
  }

  SalesReturn copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    double? amount,
    String? status,
    DateTime? returnDate,
    String? deliveryNumber,
    QuotationStatus? statusInfo,
    String? reason,
    String? refundMethod,
    String? warehouse,
    String? approvedBy,
    String? phone,
    String? email,
    String? billingAddress,
    String? shippingAddress,
    String? associatedBy,
    String? pickupAddress,
    String? notes,
    bool? canConfirm,
    bool? canReceive,
    bool? canCancel,
    bool? canDelete,
    bool? canEditItems,
    DateTime? createdAt,
    List<ReturnLineItem>? lineItems,
    bool clearReason = false,
    bool clearRefundMethod = false,
    bool clearWarehouse = false,
    bool clearApprovedBy = false,
    bool clearPhone = false,
    bool clearPickupAddress = false,
    bool clearNotes = false,
  }) {
    return SalesReturn(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      returnDate: returnDate ?? this.returnDate,
      deliveryNumber: deliveryNumber ?? this.deliveryNumber,
      statusInfo: statusInfo ?? this.statusInfo,
      reason: clearReason ? null : (reason ?? this.reason),
      refundMethod:
          clearRefundMethod ? null : (refundMethod ?? this.refundMethod),
      warehouse: clearWarehouse ? null : (warehouse ?? this.warehouse),
      approvedBy: clearApprovedBy ? null : (approvedBy ?? this.approvedBy),
      phone: clearPhone ? null : (phone ?? this.phone),
      email: email ?? this.email,
      billingAddress: billingAddress ?? this.billingAddress,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      associatedBy: associatedBy ?? this.associatedBy,
      pickupAddress:
          clearPickupAddress ? null : (pickupAddress ?? this.pickupAddress),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      lineItems: lineItems ?? this.lineItems,
      canConfirm: canConfirm ?? this.canConfirm,
      canReceive: canReceive ?? this.canReceive,
      canCancel: canCancel ?? this.canCancel,
      canDelete: canDelete ?? this.canDelete,
      canEditItems: canEditItems ?? this.canEditItems,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        orderNumber,
        customerName,
        amount,
        status,
        returnDate,
        deliveryNumber,
        statusInfo,
        reason,
        refundMethod,
        warehouse,
        approvedBy,
        phone,
        email,
        billingAddress,
        shippingAddress,
        associatedBy,
        pickupAddress,
        notes,
        canConfirm,
        canReceive,
        canCancel,
        canDelete,
        canEditItems,
        createdAt,
        lineItems,
      ];
}

String _returnCustomerName(
  Map<String, dynamic> json,
  Map<String, dynamic>? customer,
) {
  if (customer == null) return jsonText(jsonAt(json, 'CustomerName'));
  return jsonText(jsonAt(customer, 'Name'));
}

String? _returnCustomerText(Map<String, dynamic>? customer, String key) {
  if (customer == null) return null;
  return _blankToNull(jsonText(jsonAt(customer, key)));
}

String? _blankToNull(String text) => text.isEmpty ? null : text;

bool _actionFlag(Map<String, dynamic>? actions, String key) {
  if (actions == null) return false;
  return jsonFlag(jsonAt(actions, key));
}

QuotationStatus? _returnStatus(Map<String, dynamic>? statusMap) {
  if (statusMap == null) return null;
  final parsed = QuotationStatus.fromJson(statusMap);
  if (parsed.label.isNotEmpty) return parsed;
  final name = jsonText(jsonAt(statusMap, 'Name'));
  final color = jsonText(jsonAt(statusMap, 'Color'));
  return QuotationStatus(
    id: parsed.id,
    code: parsed.code,
    label: name,
    severity: parsed.severity.isEmpty ? color : parsed.severity,
  );
}

bool _canEditItems(
  Map<String, dynamic> json,
  Map<String, dynamic>? actions,
) {
  if (jsonFlag(jsonAt(json, 'CanEditItems'))) return true;
  return _actionFlag(actions, 'CanEditItems');
}

ReturnLineItem returnLineItemFromJson(Map<String, dynamic> json) {
  return ReturnLineItem(
    id: jsonText(jsonAt(json, 'Id')),
    itemId: jsonText(jsonAt(json, 'ItemId')),
    name: jsonText(jsonAt(json, 'ItemDisplayName')),
    sku: _blankToNull(jsonText(jsonAt(json, 'ItemNumber'))),
    quantity: jsonNumber(jsonAt(json, 'ReturnedQuantity')),
    deliveredQuantity: jsonNumber(jsonAt(json, 'DeliveredQuantity')),
    unit: jsonText(jsonAt(json, 'UnitMeasureName')),
    unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
    lineTotal: jsonNumber(jsonAt(json, 'TotalAmount')),
    issueNote: _blankToNull(jsonText(jsonAt(json, 'IssueNote'))),
  );
}
