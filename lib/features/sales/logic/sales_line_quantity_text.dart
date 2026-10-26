import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

class SalesLineQuantityText {
  const SalesLineQuantityText({required this.primary, required this.stored});

  final String primary;
  final String stored;

  String get combined {
    if (stored.isEmpty) return primary;
    return '$primary ($stored)';
  }
}

String formatSalesQuantity(double quantity) {
  if (quantity == quantity.roundToDouble()) return quantity.toInt().toString();
  return quantity.toString();
}

SalesLineQuantityText salesOrderLineQuantityText(SalesOrderLineItem item) {
  return salesLineQuantityText(
    enteredQuantity: item.enteredQuantity,
    enteredUnitName: item.enteredUnitMeasureName,
    enteredUnitId: item.enteredUnitMeasureId,
    storedQuantity: item.quantity,
    storedUnitName: item.unit,
    storedUnitId: item.unitMeasureId,
  );
}

SalesLineQuantityText salesLineQuantityText({
  required double enteredQuantity,
  required String enteredUnitName,
  required String enteredUnitId,
  required double storedQuantity,
  required String storedUnitName,
  required String storedUnitId,
}) {
  final name = enteredUnitName.trim().isEmpty
      ? storedUnitName.trim()
      : enteredUnitName.trim();
  final primary = '${formatSalesQuantity(enteredQuantity)} $name'.trim();
  if (!_unitsDiffer(enteredUnitId, storedUnitId)) {
    return SalesLineQuantityText(primary: primary, stored: '');
  }
  final stored =
      '= ${formatSalesQuantity(storedQuantity)} ${storedUnitName.trim()}'
          .trim();
  return SalesLineQuantityText(primary: primary, stored: stored);
}

bool _unitsDiffer(String enteredUnitId, String storedUnitId) {
  final entered = enteredUnitId.trim();
  final stored = storedUnitId.trim();
  if (entered.isEmpty || stored.isEmpty) return false;
  return entered != stored;
}
