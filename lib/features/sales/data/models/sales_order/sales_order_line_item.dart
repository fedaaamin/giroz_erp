import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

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
  });

  final String id;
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
      quantity: jsonInt(jsonAt(json, 'Quantity')),
      unit: unitName.isEmpty ? 'pcs' : unitName,
      unitPrice: jsonNumber(jsonAt(json, 'UnitPrice')),
      discountPercent: jsonNumber(jsonAt(json, 'DiscountPercentage')),
      discountValue: jsonNumber(jsonAt(json, 'DiscountValue')),
      itemId: jsonText(jsonAt(json, 'ItemId')),
      unitMeasureId: _unitMeasureIdFrom(json),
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

  double get lineSubtotal => quantity * unitPrice;
  /// Line discount = per-unit discount × quantity.
  double get discountAmount => discountValue * quantity;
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
