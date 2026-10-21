import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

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

  /// Seeded demo used by Sales Analytics + Favorite Dashboard.
  static const demo = SalesDashboard(
    totalSales: 3697506.15,
    returnsAmount: 559232.5,
    netRevenue: 3138273.65,
    quotationBars: [
      SalesStatusBar(
        id: 'confirmed',
        fraction: 0.50,
        totalValue: 500000,
        colorValue: 0xFF004AC6,
      ),
      SalesStatusBar(
        id: 'cancelled',
        fraction: 0.90,
        totalValue: 900000,
        colorValue: 0xFFEF5350,
      ),
      SalesStatusBar(
        id: 'draft',
        fraction: 0.35,
        totalValue: 350000,
        colorValue: 0xFF90A4AE,
      ),
    ],
    orderBars: [
      SalesStatusBar(
        id: 'partially',
        fraction: 0.15,
        totalValue: 150000,
        colorValue: 0xFFFFB74D,
      ),
      SalesStatusBar(
        id: 'fully',
        fraction: 0.55,
        totalValue: 550000,
        colorValue: 0xFF66BB6A,
      ),
      SalesStatusBar(
        id: 'draft',
        fraction: 0.15,
        totalValue: 150000,
        colorValue: 0xFF90A4AE,
      ),
      SalesStatusBar(
        id: 'confirmed',
        fraction: 1.0,
        totalValue: 1000000,
        colorValue: 0xFFFF8A80,
      ),
      SalesStatusBar(
        id: 'cancelled',
        fraction: 0.10,
        totalValue: 100000,
        colorValue: 0xFFEF5350,
      ),
    ],
    topCustomers: [
      SalesTopCustomer(
        name: 'Global Solutions Inc',
        amount: 1200000,
        tier: 'Enterprise',
        featured: true,
      ),
      SalesTopCustomer(name: 'TechNova', amount: 450000, tier: 'Growth'),
      SalesTopCustomer(name: 'Apex', amount: 380000, tier: 'Growth'),
    ],
    salesPersons: [
      'Ahmed C',
      'Mounir MM',
      'Tomy D',
      'Sara K',
      'Omar H',
      'Khaled',
      'David',
    ],
    customerRankings: [
      SalesRankingEntry(rank: 1, name: 'Global Solutions Inc', amount: 1270000),
      SalesRankingEntry(rank: 2, name: 'TechNova', amount: 837500),
      SalesRankingEntry(rank: 3, name: 'Apex', amount: 410000),
      SalesRankingEntry(rank: 4, name: 'Coca Trading', amount: 295000),
      SalesRankingEntry(rank: 5, name: 'Giroz Holdings', amount: 248000),
      SalesRankingEntry(rank: 6, name: 'Nile Retail', amount: 192000),
      SalesRankingEntry(rank: 7, name: 'Orbit Supplies', amount: 156000),
      SalesRankingEntry(rank: 8, name: 'Summit Corp', amount: 121000),
      SalesRankingEntry(rank: 9, name: 'Desert Mart', amount: 98000),
    ],
    teamRankings: [
      SalesRankingEntry(rank: 1, name: 'Alpha Squad', amount: 2140000),
      SalesRankingEntry(rank: 2, name: 'Nexus East', amount: 1685000),
      SalesRankingEntry(rank: 3, name: 'Gulf Stars', amount: 1220000),
      SalesRankingEntry(rank: 4, name: 'Coastal Unit', amount: 875000),
      SalesRankingEntry(rank: 5, name: 'Metro Force', amount: 640000),
      SalesRankingEntry(rank: 6, name: 'Desert Lions', amount: 512000),
      SalesRankingEntry(rank: 7, name: 'Orbit Crew', amount: 398000),
      SalesRankingEntry(rank: 8, name: 'Summit Team', amount: 275000),
    ],
  );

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

class SalesStatusBar extends Equatable {
  const SalesStatusBar({
    required this.id,
    required this.fraction,
    required this.colorValue,
    this.label = '',
    this.totalValue = 0,
  });

  /// confirmed | cancelled | draft | partially | fully
  final String id;
  final String label;
  final double fraction;
  final double totalValue;
  final int colorValue;

  @override
  List<Object?> get props => [id, label, fraction, totalValue, colorValue];
}

class SalesTopCustomer extends Equatable {
  const SalesTopCustomer({
    required this.name,
    required this.amount,
    required this.tier,
    this.featured = false,
  });

  final String name;
  final double amount;
  final String tier;
  final bool featured;

  @override
  List<Object?> get props => [name, amount, tier, featured];
}

class SalesRankingEntry extends Equatable {
  const SalesRankingEntry({
    required this.rank,
    required this.name,
    required this.amount,
  });

  final int rank;
  final String name;
  final double amount;

  @override
  List<Object?> get props => [rank, name, amount];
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
