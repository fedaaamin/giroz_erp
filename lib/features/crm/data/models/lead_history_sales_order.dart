import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One sales order row inside a lead history item. Extra keys are ignored.
class LeadHistorySalesOrder extends Equatable {
  const LeadHistorySalesOrder({
    required this.id,
    required this.number,
    required this.title,
  });

  final String id;
  final String number;
  final String title;

  factory LeadHistorySalesOrder.fromJson(Map<String, dynamic> json) {
    return LeadHistorySalesOrder(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'Number')),
      title: jsonText(jsonAt(json, 'Title')),
    );
  }

  @override
  List<Object?> get props => [id, number, title];
}
