import 'package:flutter_test/flutter_test.dart';
import 'package:giroz_erp/features/sales/logic/category_unit_equivalent.dart';

void main() {
  test('40 M2 Ratio 40 IsSmaller equals 1 ceramic carton', () {
    final equivalent = categoryUnitEquivalent(
      quantity: 40,
      unitRefRatio: 40,
      unitIsSmaller: true,
    );

    expect(equivalent, 1);
  });

  test('IsSmaller false multiplies quantity by Ratio', () {
    final equivalent = categoryUnitEquivalent(
      quantity: 2,
      unitRefRatio: 40,
      unitIsSmaller: false,
    );

    expect(equivalent, 80);
  });

  test('same unit as the category unit hides the hint', () {
    expect(
      showCategoryUnitHint(
        hasCategoryBinding: true,
        selectedUnitId: 'carton-id',
        categoryUnitId: 'carton-id',
      ),
      isFalse,
    );
  });

  test('IsUnitUOM false ceils 1.1 to 2', () {
    final quantity = adjustedSalesQuantity(
      quantity: 1.1,
      isUnitUom: false,
      isCategoryUnitDiscrete: false,
      hasCategoryBinding: false,
      selectedUnitId: 'm2-id',
      categoryUnitId: 'carton-id',
      unitRefRatio: 40,
      unitIsSmaller: true,
    );

    expect(quantity, 2);
  });

  test('IsUnitUOM true keeps 1.1', () {
    final quantity = adjustedSalesQuantity(
      quantity: 1.1,
      isUnitUom: true,
      isCategoryUnitDiscrete: false,
      hasCategoryBinding: false,
      selectedUnitId: 'm2-id',
      categoryUnitId: 'carton-id',
      unitRefRatio: 40,
      unitIsSmaller: true,
    );

    expect(quantity, 1.1);
  });

  test('50 M2 ceils the carton and rewrites the quantity to 80', () {
    final quantity = adjustedSalesQuantity(
      quantity: 50,
      isUnitUom: false,
      isCategoryUnitDiscrete: true,
      hasCategoryBinding: true,
      selectedUnitId: 'm2-id',
      categoryUnitId: 'carton-id',
      unitRefRatio: 40,
      unitIsSmaller: true,
    );
    final hint = hintCategoryQuantity(
      quantity: 50,
      isCategoryUnitDiscrete: true,
      unitRefRatio: 40,
      unitIsSmaller: true,
    );

    expect(quantity, 80);
    expect(hint, 2);
  });

  test('decimal 2.3 converts through the ceiled base to 2.5', () {
    final quantity = adjustedSalesQuantity(
      quantity: 2.3,
      isUnitUom: false,
      isCategoryUnitDiscrete: true,
      hasCategoryBinding: true,
      selectedUnitId: 'm2-id',
      categoryUnitId: 'carton-id',
      unitRefRatio: 0.4,
    );

    expect(quantity, 2.5);
  });

  test('40 M2 already equals 1 carton so the quantity stays', () {
    final quantity = adjustedSalesQuantity(
      quantity: 40,
      isUnitUom: false,
      isCategoryUnitDiscrete: true,
      hasCategoryBinding: true,
      selectedUnitId: 'm2-id',
      categoryUnitId: 'carton-id',
      unitRefRatio: 40,
      unitIsSmaller: true,
    );
    final hint = hintCategoryQuantity(
      quantity: 40,
      isCategoryUnitDiscrete: true,
      unitRefRatio: 40,
      unitIsSmaller: true,
    );

    expect(quantity, 40);
    expect(hint, 1);
  });

  test('missing ratio counts as 1', () {
    final equivalent = categoryUnitEquivalent(
      quantity: 4,
      unitRefRatio: 0,
    );

    expect(equivalent, 4);
    expect(
      showCategoryUnitHint(
        hasCategoryBinding: false,
        selectedUnitId: 'm2-id',
        categoryUnitId: 'carton-id',
      ),
      isFalse,
    );
  });
}
