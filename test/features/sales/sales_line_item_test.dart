import 'package:flutter_test/flutter_test.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_payload.dart';

void main() {
  test('missing entered fields copy the stored pair', () {
    final item = SalesOrderLineItem.fromJson({
      'ItemDisplayName': 'Tile',
      'Quantity': 10,
      'UnitMeasureId': 'piece-id',
      'UnitMeasureName': 'Piece',
      'UnitPrice': 5,
    });

    expect(item.quantity, 10);
    expect(item.enteredQuantity, 10);
    expect(item.enteredUnitMeasureId, 'piece-id');
    expect(item.enteredUnitMeasureName, 'Piece');
    expect(item.total, 50);
  });

  test('entered pair is kept and money uses it', () {
    final item = SalesOrderLineItem.fromJson({
      'ItemDisplayName': 'Tile',
      'Quantity': 24,
      'UnitMeasureId': 'piece-id',
      'UnitMeasureName': 'Piece',
      'EnteredQuantity': 2,
      'EnteredUnitMeasureId': 'carton-id',
      'EnteredUnitMeasureName': 'Carton',
      'UnitPrice': 5,
    });

    expect(item.quantity, 24);
    expect(item.enteredQuantity, 2);
    expect(item.enteredUnitMeasureName, 'Carton');
    expect(item.lineSubtotal, 10);
    expect(item.total, 10);
  });

  test('catalog row reads binding and unit ratios', () {
    final item = QuotationCatalogItem.fromJson({
      'ItemId': 'item-1',
      'DisplayName': 'test Ceramic 1',
      'ItemNumber': '014',
      'DefaultPrice': 12,
      'UnitMeasureId': 'm2-id',
      'UnitMeasureName': "M'2",
      'IsUnitUOM': false,
      'HasCategoryBinding': true,
      'CategoryUnitMeasureId': 'carton-id',
      'CategoryUnitMeasureName': 'Ceramic Carton',
      'CategoryRefRatio': 1,
      'IsCategoryUnitDiscrete': true,
      'ItemUOMs': [
        {'Id': 'carton-id', 'Name': 'Ceramic Carton', 'RefRatio': 1},
        {'Id': 'm2-id', 'Name': "M'2", 'RefRatio': null},
      ],
    });

    expect(item.hasCategoryBinding, isTrue);
    expect(item.categoryRefRatio, 1);
    expect(item.isCategoryUnitDiscrete, isTrue);
    expect(item.itemUoms.first.refRatio, 1);
    expect(item.itemUoms.last.refRatio, 1);
  });

  test('quotation item copy keeps the entered pair on the order line', () {
    final line = orderLineFromQuotationItem({
      'ItemId': 'item-1',
      'ItemDisplayName': 'Tile',
      'Quantity': 24,
      'UnitMeasureId': 'piece-id',
      'UnitMeasureName': 'Piece',
      'EnteredQuantity': 2,
      'EnteredUnitMeasureId': 'carton-id',
      'EnteredUnitMeasureName': 'Carton',
      'UnitPrice': 5,
    });

    expect(line.quantity, 24);
    expect(line.unitMeasureId, 'piece-id');
    expect(line.enteredQuantity, 2);
    expect(line.enteredUnitMeasureId, 'carton-id');
  });
}
