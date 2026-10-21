import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// Payload from `POST /api/sales/quotations/{id}/convert-to-order`.
class QuotationConvertResult extends Equatable {
  const QuotationConvertResult({
    required this.quotationId,
    required this.salesOrderId,
    required this.salesOrderNumber,
    this.message = '',
  });

  final String quotationId;
  final String salesOrderId;
  final String salesOrderNumber;
  final String message;

  factory QuotationConvertResult.fromJson(Map<String, dynamic> json) {
    final salesOrderId = jsonText(jsonAt(json, 'SalesOrderId'));
    final orderId = jsonText(jsonAt(json, 'OrderId'));
    return QuotationConvertResult(
      quotationId: jsonText(jsonAt(json, 'QuotationId')),
      salesOrderId: salesOrderId.isNotEmpty ? salesOrderId : orderId,
      salesOrderNumber: () {
        final number = jsonText(jsonAt(json, 'SalesOrderNumber'));
        if (number.isNotEmpty) return number;
        return jsonText(jsonAt(json, 'OrderNumber'));
      }(),
      message: jsonText(jsonAt(json, 'Message')),
    );
  }

  @override
  List<Object?> get props => [
        quotationId,
        salesOrderId,
        salesOrderNumber,
        message,
      ];
}
