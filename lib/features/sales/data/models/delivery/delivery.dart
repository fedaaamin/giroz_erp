import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

class Delivery extends Equatable {
  const Delivery({
    required this.id,
    required this.number,
    required this.orderNumber,
    required this.customerName,
    required this.status,
    required this.deliveryDate,
    this.trackingNumber,
    this.driverName,
    this.phone,
    this.carrier,
    this.shippingAddress,
    this.packagesCount = 1,
    this.notes,
    this.createdAt,
    this.lineItems = const [],
    this.salesOrderId,
    this.expectedDate,
    this.customerEmail,
    this.billingAddress,
    this.totalAmount = 0,
    this.currency = 'EGP',
    this.statusSeverity = '',
    this.canMarkDelivered = false,
    this.canCancel = false,
    this.canDelete = false,
  });

  final String id;
  final String number;
  final String orderNumber;
  final String customerName;
  final String status;
  final DateTime deliveryDate;
  final String? trackingNumber;
  final String? driverName;
  final String? phone;
  final String? carrier;
  final String? shippingAddress;
  final int packagesCount;
  final String? notes;
  final DateTime? createdAt;
  final List<SalesOrderLineItem> lineItems;
  final String? salesOrderId;
  final DateTime? expectedDate;
  final String? customerEmail;
  final String? billingAddress;
  final double totalAmount;
  final String currency;
  final String statusSeverity;
  final bool canMarkDelivered;
  final bool canCancel;
  final bool canDelete;

  factory Delivery.fromJson(Map<String, dynamic> json) {
    final customer = jsonMap(jsonAt(json, 'Customer'));
    final statusMap = jsonMap(jsonAt(json, 'Status'));
    final actions = jsonMap(jsonAt(json, 'AvailableActions'));
    final statusLabel = statusMap == null
        ? jsonText(jsonAt(json, 'Status'))
        : jsonText(jsonAt(statusMap, 'Label'));
    final notes = jsonText(jsonAt(json, 'Notes'));
    return Delivery(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'DeliveryNumber')),
      orderNumber: jsonText(jsonAt(json, 'SalesOrderNumber')),
      salesOrderId: _textOrNull(jsonAt(json, 'SalesOrderId')),
      customerName: customer == null
          ? jsonText(jsonAt(json, 'CustomerName'))
          : jsonText(jsonAt(customer, 'Name')),
      status: statusLabel,
      statusSeverity: statusMap == null
          ? ''
          : jsonText(jsonAt(statusMap, 'Severity')),
      deliveryDate: jsonDate(jsonAt(json, 'ShipDate')) ?? DateTime.now(),
      expectedDate: jsonDate(jsonAt(json, 'ExpectedDate')),
      phone: customer == null ? null : _textOrNull(jsonAt(customer, 'Phone')),
      customerEmail:
          customer == null ? null : _textOrNull(jsonAt(customer, 'Email')),
      billingAddress: customer == null
          ? null
          : _textOrNull(jsonAt(customer, 'BillingAddress')),
      shippingAddress: _shippingAddress(json, customer),
      notes: notes.isEmpty ? null : notes,
      totalAmount: jsonNumber(jsonAt(json, 'TotalAmount')),
      currency: _currencyCode(json),
      canMarkDelivered: _deliveryFlag(json, actions, 'CanMarkDelivered'),
      canCancel: _deliveryFlag(json, actions, 'CanCancel'),
      canDelete: _deliveryFlag(json, actions, 'CanDelete'),
      lineItems: [
        for (final row in jsonMaps(jsonAt(json, 'LineItems')))
          SalesOrderLineItem.fromJson(row),
      ],
    );
  }

  static String? _textOrNull(Object? raw) {
    final text = jsonText(raw);
    return text.isEmpty ? null : text;
  }

  static String? _shippingAddress(
    Map<String, dynamic> json,
    Map<String, dynamic>? customer,
  ) {
    final structured = jsonMap(jsonAt(json, 'ShippingAddress'));
    if (structured != null) {
      final parts = [
        jsonText(jsonAt(structured, 'Street')),
        jsonText(jsonAt(structured, 'City')),
        jsonText(jsonAt(structured, 'State')),
        jsonText(jsonAt(structured, 'Country')),
        jsonText(jsonAt(structured, 'ZipCode')),
      ].where((part) => part.isNotEmpty).join(', ');
      if (parts.isNotEmpty) return parts;
    }
    if (customer == null) return null;
    return _textOrNull(jsonAt(customer, 'ShippingAddress'));
  }

  Delivery copyWith({
    String? id,
    String? number,
    String? orderNumber,
    String? customerName,
    String? status,
    DateTime? deliveryDate,
    String? trackingNumber,
    String? driverName,
    String? phone,
    String? carrier,
    String? shippingAddress,
    int? packagesCount,
    String? notes,
    DateTime? createdAt,
    List<SalesOrderLineItem>? lineItems,
    String? salesOrderId,
    DateTime? expectedDate,
    String? customerEmail,
    String? billingAddress,
    double? totalAmount,
    String? currency,
    String? statusSeverity,
    bool? canMarkDelivered,
    bool? canCancel,
    bool? canDelete,
    bool clearTracking = false,
    bool clearDriver = false,
    bool clearPhone = false,
    bool clearCarrier = false,
    bool clearAddress = false,
    bool clearNotes = false,
  }) {
    return Delivery(
      id: id ?? this.id,
      number: number ?? this.number,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      trackingNumber:
          clearTracking ? null : (trackingNumber ?? this.trackingNumber),
      driverName: clearDriver ? null : (driverName ?? this.driverName),
      phone: clearPhone ? null : (phone ?? this.phone),
      carrier: clearCarrier ? null : (carrier ?? this.carrier),
      shippingAddress:
          clearAddress ? null : (shippingAddress ?? this.shippingAddress),
      packagesCount: packagesCount ?? this.packagesCount,
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      lineItems: lineItems ?? this.lineItems,
      salesOrderId: salesOrderId ?? this.salesOrderId,
      expectedDate: expectedDate ?? this.expectedDate,
      customerEmail: customerEmail ?? this.customerEmail,
      billingAddress: billingAddress ?? this.billingAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      statusSeverity: statusSeverity ?? this.statusSeverity,
      canMarkDelivered: canMarkDelivered ?? this.canMarkDelivered,
      canCancel: canCancel ?? this.canCancel,
      canDelete: canDelete ?? this.canDelete,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        orderNumber,
        customerName,
        status,
        deliveryDate,
        trackingNumber,
        driverName,
        phone,
        carrier,
        shippingAddress,
        packagesCount,
        notes,
        createdAt,
        lineItems,
        salesOrderId,
        expectedDate,
        customerEmail,
        billingAddress,
        totalAmount,
        currency,
        statusSeverity,
        canMarkDelivered,
        canCancel,
        canDelete,
      ];
}

String _currencyCode(Map<String, dynamic> json) {
  final code = jsonText(jsonAt(json, 'CurrencyCode'));
  if (code.isNotEmpty) return code;
  return 'EGP';
}

bool _deliveryFlag(
  Map<String, dynamic> json,
  Map<String, dynamic>? actions,
  String key,
) {
  final root = jsonAt(json, key);
  if (root != null) return jsonFlag(root);
  if (actions == null) return false;
  return jsonFlag(jsonAt(actions, key));
}
