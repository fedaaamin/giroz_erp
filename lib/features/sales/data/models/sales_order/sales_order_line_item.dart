import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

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
    double? enteredQuantity,
    String? enteredUnitMeasureId,
    String? enteredUnitMeasureName,
    this.hasCategoryBinding = false,
    this.isUnitUom = true,
    this.categoryUnitMeasureId = '',
    this.categoryUnitMeasureName = '',
    this.categoryRefRatio = 1,
    this.selectedUnitRefRatio = 1,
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
  })  : enteredQuantity = enteredQuantity ?? quantity,
        enteredUnitMeasureId = enteredUnitMeasureId ?? unitMeasureId,
        enteredUnitMeasureName = enteredUnitMeasureName ?? unit;

  final String id;
  final String name;
  final String? sku;
  final String? description;
  final double quantity;
  final String unit;
  final double enteredQuantity;
  final String enteredUnitMeasureId;
  final String enteredUnitMeasureName;
  final bool hasCategoryBinding;
  final bool isUnitUom;
  final String categoryUnitMeasureId;
  final String categoryUnitMeasureName;
  final double categoryRefRatio;
  final double selectedUnitRefRatio;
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
    final storedUnitId = _unitMeasureIdFrom(json);
    final storedQuantity = jsonNumber(jsonAt(json, 'Quantity'));
    final enteredQuantityRaw = jsonAt(json, 'EnteredQuantity');
    final enteredUnitIdRaw = jsonAt(json, 'EnteredUnitMeasureId');
    final enteredUnitNameRaw = jsonAt(json, 'EnteredUnitMeasureName');
    final resolvedUnit = unitName.isEmpty ? 'pcs' : unitName;
    final enteredUnitId = enteredUnitIdRaw == null
        ? storedUnitId
        : jsonText(enteredUnitIdRaw);
    final bindingRaw = jsonAt(json, 'HasCategoryBinding');
    final unitUomRaw = jsonAt(json, 'IsUnitUOM');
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
      quantity: storedQuantity,
      unit: resolvedUnit,
      enteredQuantity: enteredQuantityRaw == null
          ? storedQuantity
          : jsonNumber(enteredQuantityRaw),
      enteredUnitMeasureId: enteredUnitId,
      enteredUnitMeasureName: enteredUnitNameRaw == null
          ? resolvedUnit
          : jsonText(enteredUnitNameRaw),
      hasCategoryBinding: bindingRaw == null
          ? _pairsDiffer(enteredUnitId, storedUnitId)
          : jsonFlag(bindingRaw),
      isUnitUom: unitUomRaw == null ? true : jsonFlag(unitUomRaw),
      categoryUnitMeasureId: jsonText(jsonAt(json, 'CategoryUnitMeasureId')),
      categoryUnitMeasureName: jsonText(
        jsonAt(json, 'CategoryUnitMeasureName'),
      ),
      categoryRefRatio: refRatioOrOne(jsonAt(json, 'CategoryRefRatio')),
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      discountPercent: jsonNumber(jsonAt(json, 'DiscountPercentage')),
      discountValue: jsonNumber(jsonAt(json, 'DiscountValue')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      unitMeasureId: storedUnitId,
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

  static bool _pairsDiffer(String enteredUnitId, String storedUnitId) {
    if (enteredUnitId.trim().isEmpty || storedUnitId.trim().isEmpty) {
      return false;
    }
    return enteredUnitId.trim() != storedUnitId.trim();
  }

  double get lineSubtotal => enteredQuantity * unitPrice;
  /// Line discount = per-unit discount × entered quantity.
  double get discountAmount => discountValue * enteredQuantity;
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
    double? quantity,
    String? unit,
    double? enteredQuantity,
    String? enteredUnitMeasureId,
    String? enteredUnitMeasureName,
    bool? hasCategoryBinding,
    bool? isUnitUom,
    String? categoryUnitMeasureId,
    String? categoryUnitMeasureName,
    double? categoryRefRatio,
    double? selectedUnitRefRatio,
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
      enteredQuantity: enteredQuantity ?? this.enteredQuantity,
      enteredUnitMeasureId:
          enteredUnitMeasureId ?? this.enteredUnitMeasureId,
      enteredUnitMeasureName:
          enteredUnitMeasureName ?? this.enteredUnitMeasureName,
      hasCategoryBinding: hasCategoryBinding ?? this.hasCategoryBinding,
      isUnitUom: isUnitUom ?? this.isUnitUom,
      categoryUnitMeasureId:
          categoryUnitMeasureId ?? this.categoryUnitMeasureId,
      categoryUnitMeasureName:
          categoryUnitMeasureName ?? this.categoryUnitMeasureName,
      categoryRefRatio: categoryRefRatio ?? this.categoryRefRatio,
      selectedUnitRefRatio:
          selectedUnitRefRatio ?? this.selectedUnitRefRatio,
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
        enteredQuantity,
        enteredUnitMeasureId,
        enteredUnitMeasureName,
        hasCategoryBinding,
        isUnitUom,
        categoryUnitMeasureId,
        categoryUnitMeasureName,
        categoryRefRatio,
        selectedUnitRefRatio,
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
