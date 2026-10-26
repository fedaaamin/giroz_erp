/// Typed amount converted into the category unit.
///
/// `equivalent = (quantity * unitRefRatio) / categoryRefRatio`.
/// A zero ratio counts as 1.
double categoryUnitEquivalent({
  required double quantity,
  required double unitRefRatio,
  required double categoryRefRatio,
}) {
  final from = _ratioOrOne(unitRefRatio);
  final base = _ratioOrOne(categoryRefRatio);
  return (quantity * from) / base;
}

/// `IsUnitUOM` false lifts a fractional quantity to the next whole number.
double ceilSalesQuantity(double quantity) {
  if (quantity == quantity.truncateToDouble()) return quantity;
  return quantity.ceilToDouble();
}

/// Hint amount. Discrete binding ceils a fractional category equivalent.
double hintCategoryQuantity({
  required double quantity,
  required bool isCategoryUnitDiscrete,
  required double unitRefRatio,
  required double categoryRefRatio,
}) {
  final equivalent = categoryUnitEquivalent(
    quantity: quantity,
    unitRefRatio: unitRefRatio,
    categoryRefRatio: categoryRefRatio,
  );
  if (!isCategoryUnitDiscrete || _isWhole(equivalent)) {
    return _isWhole(equivalent) ? equivalent.roundToDouble() : equivalent;
  }
  return equivalent.ceilToDouble();
}

/// Quantity written back after the user leaves the field or changes unit.
///
/// Discrete binding converts the typed amount, including a decimal, into the
/// category unit. A fractional base is ceiled, then the typed amount is solved
/// so it equals that whole base. The solved amount is not ceiled again.
/// `IsUnitUOM` false ceils only when that base solve does not apply.
double adjustedSalesQuantity({
  required double quantity,
  required bool isUnitUom,
  required bool isCategoryUnitDiscrete,
  required bool hasCategoryBinding,
  required String selectedUnitId,
  required String categoryUnitId,
  required double unitRefRatio,
  required double categoryRefRatio,
}) {
  if (_usesDiscreteBase(
    isCategoryUnitDiscrete: isCategoryUnitDiscrete,
    hasCategoryBinding: hasCategoryBinding,
    selectedUnitId: selectedUnitId,
    categoryUnitId: categoryUnitId,
  )) {
    return _cleanQuantity(
      _quantityForCeiledBase(
        quantity: quantity,
        unitRefRatio: unitRefRatio,
        categoryRefRatio: categoryRefRatio,
      ),
    );
  }
  final typed = isUnitUom ? quantity : ceilSalesQuantity(quantity);
  return _cleanQuantity(typed);
}

bool _usesDiscreteBase({
  required bool isCategoryUnitDiscrete,
  required bool hasCategoryBinding,
  required String selectedUnitId,
  required String categoryUnitId,
}) {
  if (!isCategoryUnitDiscrete) return false;
  return showCategoryUnitHint(
    hasCategoryBinding: hasCategoryBinding,
    selectedUnitId: selectedUnitId,
    categoryUnitId: categoryUnitId,
  );
}

double _quantityForCeiledBase({
  required double quantity,
  required double unitRefRatio,
  required double categoryRefRatio,
}) {
  final equivalent = categoryUnitEquivalent(
    quantity: quantity,
    unitRefRatio: unitRefRatio,
    categoryRefRatio: categoryRefRatio,
  );
  if (_isWhole(equivalent)) return quantity;
  final base = equivalent.ceilToDouble();
  final from = _ratioOrOne(unitRefRatio);
  final category = _ratioOrOne(categoryRefRatio);
  return (base * category) / from;
}

double _cleanQuantity(double quantity) {
  final rounded = double.parse(quantity.toStringAsFixed(8));
  if (_isWhole(rounded)) return rounded.roundToDouble();
  return rounded;
}

double _ratioOrOne(double ratio) => ratio == 0 ? 1 : ratio;

bool _isWhole(double value) => (value - value.roundToDouble()).abs() < 1e-8;

/// Hint only when binding is on and the picked unit is not the category unit.
bool showCategoryUnitHint({
  required bool hasCategoryBinding,
  required String selectedUnitId,
  required String categoryUnitId,
}) {
  if (!hasCategoryBinding) return false;
  if (selectedUnitId.trim().isEmpty) return false;
  if (categoryUnitId.trim().isEmpty) return false;
  return selectedUnitId.trim() != categoryUnitId.trim();
}
