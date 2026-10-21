import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_status_bar.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_top_customer.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_ranking_entry.dart';

class SalesDashboard extends Equatable {
  const SalesDashboard({
    required this.totalSales,
    required this.returnsAmount,
    required this.netRevenue,
    required this.quotationBars,
    required this.orderBars,
    required this.topCustomers,
    required this.salesPersons,
    required this.customerRankings,
    required this.teamRankings,
  });



  final double totalSales;
  final double returnsAmount;
  final double netRevenue;
  final List<SalesStatusBar> quotationBars;
  final List<SalesStatusBar> orderBars;
  final List<SalesTopCustomer> topCustomers;
  final List<String> salesPersons;
  final List<SalesRankingEntry> customerRankings;
  final List<SalesRankingEntry> teamRankings;

  factory SalesDashboard.fromJson(Map<String, dynamic> json) {
    final ordersTotal = _metricTotal(json, 'OrdersMetric');
    final returnsTotal = _metricTotal(json, 'ReturnsMetric');
    return SalesDashboard(
      totalSales: ordersTotal,
      returnsAmount: returnsTotal,
      netRevenue: _metricTotal(json, 'DeliveriesMetric'),
      quotationBars: _statusBars(json, 'QuotationsByStatus'),
      orderBars: _statusBars(json, 'SalesOrdersByStatus'),
      topCustomers: _topCustomers(json),
      salesPersons: const [],
      customerRankings: _rankings(json, 'CustomerRankings'),
      teamRankings: _rankings(json, 'SalesTeamRankings'),
    );
  }

  @override
  List<Object?> get props => [
    totalSales,
    returnsAmount,
    netRevenue,
    quotationBars,
    orderBars,
    topCustomers,
    salesPersons,
    customerRankings,
    teamRankings,
  ];
}

double _metricTotal(Map<String, dynamic> json, String key) {
  final metric = jsonMap(jsonAt(json, key));
  if (metric == null) return 0;
  return jsonNumber(jsonAt(metric, 'TotalValue'));
}

List<SalesStatusBar> _statusBars(Map<String, dynamic> json, String key) {
  final rows = jsonMaps(jsonAt(json, key));
  var maxValue = 0.0;
  final values = <double>[];
  for (final row in rows) {
    final value = jsonNumber(jsonAt(row, 'TotalValue'));
    values.add(value);
    if (value > maxValue) maxValue = value;
  }
  return [
    for (var index = 0; index < rows.length; index++)
      _statusBar(rows[index], values[index], maxValue),
  ];
}

SalesStatusBar _statusBar(
  Map<String, dynamic> row,
  double value,
  double maxValue,
) {
  final name = jsonText(jsonAt(row, 'StatusName'));
  return SalesStatusBar(
    id: jsonText(jsonAt(row, 'StatusId')),
    label: name,
    totalValue: value,
    fraction: maxValue <= 0 ? 0 : value / maxValue,
    colorValue: _statusColor(name),
  );
}

int _statusColor(String name) {
  final status = name.toLowerCase();
  if (status.contains('cancel')) return 0xFFEF5350;
  if (status.contains('draft')) return 0xFF90A4AE;
  if (status.contains('partial')) return 0xFFFFB74D;
  if (status.contains('full')) return 0xFF66BB6A;
  if (status.contains('confirm')) return 0xFF004AC6;
  return 0xFF5C6BC0;
}

List<SalesTopCustomer> _topCustomers(Map<String, dynamic> json) {
  final rows = jsonMaps(jsonAt(json, 'TopCustomers'));
  return [
    for (var index = 0; index < rows.length; index++)
      SalesTopCustomer(
        name: jsonText(jsonAt(rows[index], 'CustomerName')),
        amount: jsonNumber(jsonAt(rows[index], 'TotalSpent')),
        tier: '',
        featured: index == 0,
      ),
  ];
}

List<SalesRankingEntry> _rankings(Map<String, dynamic> json, String key) {
  return [
    for (final row in jsonMaps(jsonAt(json, key)))
      if (jsonText(jsonAt(row, 'Name')).isNotEmpty)
        SalesRankingEntry(
          rank: jsonInt(jsonAt(row, 'Rank')),
          name: jsonText(jsonAt(row, 'Name')),
          amount: jsonNumber(jsonAt(row, 'TotalAmount')),
        ),
  ];
}
