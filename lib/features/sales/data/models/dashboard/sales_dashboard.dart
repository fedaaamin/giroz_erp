import 'package:equatable/equatable.dart';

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
      SalesStatusBar(id: 'confirmed', fraction: 0.50, colorValue: 0xFF004AC6),
      SalesStatusBar(id: 'cancelled', fraction: 0.90, colorValue: 0xFFEF5350),
      SalesStatusBar(id: 'draft', fraction: 0.35, colorValue: 0xFF90A4AE),
    ],
    orderBars: [
      SalesStatusBar(id: 'partially', fraction: 0.15, colorValue: 0xFFFFB74D),
      SalesStatusBar(id: 'fully', fraction: 0.55, colorValue: 0xFF66BB6A),
      SalesStatusBar(id: 'draft', fraction: 0.15, colorValue: 0xFF90A4AE),
      SalesStatusBar(id: 'confirmed', fraction: 1.0, colorValue: 0xFFFF8A80),
      SalesStatusBar(id: 'cancelled', fraction: 0.10, colorValue: 0xFFEF5350),
    ],
    topCustomers: [
      SalesTopCustomer(
        name: 'Global Solutions Inc',
        amount: 1200000,
        tier: 'Enterprise',
        featured: true,
      ),
      SalesTopCustomer(
        name: 'TechNova',
        amount: 450000,
        tier: 'Growth',
      ),
      SalesTopCustomer(
        name: 'Apex',
        amount: 380000,
        tier: 'Growth',
      ),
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
  });

  /// confirmed | cancelled | draft | partially | fully
  final String id;
  final double fraction;
  final int colorValue;

  @override
  List<Object?> get props => [id, fraction, colorValue];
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
