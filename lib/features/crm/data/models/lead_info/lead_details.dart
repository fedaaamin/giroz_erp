import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'lead_details_item.dart';

/// `Data` object from `GET /api/leads/history`.
class LeadDetails extends Equatable {
  const LeadDetails({
    required this.customerName,
    required this.companyName,
    required this.customerId,
    required this.customerPhone,
    required this.salesOrderCardId,
    required this.focusedLead,
    required this.leads,
  });

  final String customerName;
  final String companyName;
  final String customerId;
  final String customerPhone;
  final String salesOrderCardId;
  final LeadDetailsItem? focusedLead;
  final List<LeadDetailsItem> leads;

  LeadDetailsItem? itemFor(String leadId) {
    final focused = focusedLead;
    if (focused != null && focused.id == leadId) return focused;
    for (final item in leads) {
      if (item.id == leadId) return item;
    }
    return focused ?? (leads.isEmpty ? null : leads.first);
  }

  LeadDetails copyWith({
    String? customerName,
    String? companyName,
    String? customerId,
    String? customerPhone,
    String? salesOrderCardId,
    LeadDetailsItem? focusedLead,
    List<LeadDetailsItem>? leads,
  }) {
    return LeadDetails(
      customerName: customerName ?? this.customerName,
      companyName: companyName ?? this.companyName,
      customerId: customerId ?? this.customerId,
      customerPhone: customerPhone ?? this.customerPhone,
      salesOrderCardId: salesOrderCardId ?? this.salesOrderCardId,
      focusedLead: focusedLead ?? this.focusedLead,
      leads: leads ?? this.leads,
    );
  }

  factory LeadDetails.fromJson(Map<String, dynamic> json) {
    return LeadDetails(
      customerName: jsonText(jsonAt(json, 'CustomerName')),
      companyName: jsonText(jsonAt(json, 'CompanyName')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerPhone: jsonText(jsonAt(json, 'CustomerPhoneNumber')),
      salesOrderCardId: jsonText(jsonAt(json, 'SalesOrderCardId')),
      focusedLead: _detailsItem(jsonAt(json, 'LeadWithHistory')),
      leads: [
        for (final item in jsonMaps(jsonAt(json, 'HistoryList')))
          LeadDetailsItem.fromJson(item),
      ],
    );
  }

  @override
  List<Object?> get props => [
    customerName,
    companyName,
    customerId,
    customerPhone,
    salesOrderCardId,
    focusedLead,
    leads,
  ];
}



LeadDetailsItem? _detailsItem(Object? raw) {
  final map = jsonMap(raw);
  if (map == null) return null;
  return LeadDetailsItem.fromJson(map);
}
