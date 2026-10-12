import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One sales order row inside a lead history item. Extra keys are ignored.
class LeadHistorySalesOrder extends Equatable {
  const LeadHistorySalesOrder({
    required this.id,
    required this.number,

  });

  final String id;
  final String number;

  factory LeadHistorySalesOrder.fromJson(Map<String, dynamic> json) {
    return LeadHistorySalesOrder(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'Number')),

    );
  }

  @override
  List<Object?> get props => [id, number];
}
