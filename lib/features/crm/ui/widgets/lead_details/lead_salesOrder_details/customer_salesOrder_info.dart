// ignore_for_file: file_names

import '../../../../data/models/lead_info/lead_history_sales_order.dart';

class CustomerSalesOrderRow {
  const CustomerSalesOrderRow({
    required this.order,
    required this.leadTitle,
    required this.leadNumber,
  });

  final LeadHistorySalesOrder order;
  final String leadTitle;
  final String leadNumber;

  String get orderLabel => order.number.isEmpty ? order.id : order.number;

  String get leadLabel {
    final title = leadTitle.trim();
    if (title.isNotEmpty) return title;
    return leadNumber.trim();
  }
}
