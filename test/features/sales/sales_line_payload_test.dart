import 'package:flutter_test/flutter_test.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_payload.dart';

void main() {
  test('binding off omits entered keys', () {
    const item = SalesOrderLineItem(
      name: 'Item',
      quantity: 10,
      unitPrice: 5,
      unit: 'Piece',
      unitMeasureId: 'piece-id',
    );

    final json = salesLineQuantityJson(item);

    expect(json['Quantity'], 10);
    expect(json['UnitMeasureId'], 'piece-id');
    expect(json.containsKey('EnteredQuantity'), isFalse);
    expect(json.containsKey('EnteredUnitMeasureId'), isFalse);
  });

  test('binding on sends the typed amount as both pairs', () {
    const item = SalesOrderLineItem(
      name: 'Item',
      quantity: 2,
      unitPrice: 5,
      unit: 'Carton',
      unitMeasureId: 'carton-id',
      enteredQuantity: 2,
      enteredUnitMeasureId: 'carton-id',
      enteredUnitMeasureName: 'Carton',
      hasCategoryBinding: true,
    );

    final json = salesLineQuantityJson(item);

    expect(json['Quantity'], 2);
    expect(json['UnitMeasureId'], 'carton-id');
    expect(json['EnteredQuantity'], 2);
    expect(json['EnteredUnitMeasureId'], 'carton-id');
  });

  test('edit sends entered carton not stored 24 piece', () {
    const item = SalesOrderLineItem(
      name: 'Item',
      quantity: 24,
      unit: 'Piece',
      unitMeasureId: 'piece-id',
      unitPrice: 5,
      enteredQuantity: 2,
      enteredUnitMeasureId: 'carton-id',
      enteredUnitMeasureName: 'Carton',
      hasCategoryBinding: true,
    );

    final json = salesLineQuantityJson(item);

    expect(json['Quantity'], 2);
    expect(json['UnitMeasureId'], 'carton-id');
    expect(json['EnteredQuantity'], 2);
    expect(json['EnteredUnitMeasureId'], 'carton-id');
  });
}
