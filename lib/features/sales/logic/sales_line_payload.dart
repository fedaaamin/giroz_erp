import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

/// Quantity fields for order, quotation, and preview line bodies.
///
/// Binding off sends the typed pair only. Binding on sends that same typed
/// amount as both the plain pair and the entered pair.
Map<String, dynamic> salesLineQuantityJson(
  SalesOrderLineItem item, {
  bool emptyUnitAsNull = false,
}) {
  final quantity = item.enteredQuantity;
  final unitId = _typedUnitId(item);
  final writtenUnit = _writtenUnit(unitId, emptyUnitAsNull: emptyUnitAsNull);
  final body = <String, dynamic>{
    'Quantity': quantity,
    'UnitMeasureId': writtenUnit,
  };
  if (!_sendEnteredPair(item)) return body;
  body['EnteredQuantity'] = quantity;
  body['EnteredUnitMeasureId'] = writtenUnit;
  return body;
}

/// Quotation item row copied onto an order line. Keeps the entered pair.
SalesOrderLineItem orderLineFromQuotationItem(Map<String, dynamic> json) {
  return SalesOrderLineItem.fromJson(json);
}

String _typedUnitId(SalesOrderLineItem item) {
  final enteredId = item.enteredUnitMeasureId.trim();
  if (enteredId.isNotEmpty) return enteredId;
  return item.unitMeasureId.trim();
}

Object? _writtenUnit(String unitId, {required bool emptyUnitAsNull}) {
  if (emptyUnitAsNull && unitId.isEmpty) return null;
  return unitId;
}

bool _sendEnteredPair(SalesOrderLineItem item) {
  if (item.hasCategoryBinding) return true;
  final enteredId = item.enteredUnitMeasureId.trim();
  final storedId = item.unitMeasureId.trim();
  if (enteredId.isEmpty || storedId.isEmpty) return false;
  return enteredId != storedId;
}
