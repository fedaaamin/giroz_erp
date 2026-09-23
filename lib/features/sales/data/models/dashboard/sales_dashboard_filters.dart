import 'package:equatable/equatable.dart';

enum SalesDateRangeType {
  thisMonth,
  lastMonth,
  thisQuarter,
  thisYear,
  lastYear,
  allTime,
}

class SalesDashboardFilters extends Equatable {
  const SalesDashboardFilters({
    this.dateRangeType,
    this.salesPersons = const [],
    this.customers = const [],
  });

  final SalesDateRangeType? dateRangeType;
  final List<String> salesPersons;
  final List<String> customers;

  static const empty = SalesDashboardFilters();

  bool get isEmpty =>
      dateRangeType == null && salesPersons.isEmpty && customers.isEmpty;

  bool get isActive => !isEmpty;

  SalesDashboardFilters copyWith({
    SalesDateRangeType? dateRangeType,
    List<String>? salesPersons,
    List<String>? customers,
    bool clearDateRange = false,
  }) {
    return SalesDashboardFilters(
      dateRangeType:
          clearDateRange ? null : (dateRangeType ?? this.dateRangeType),
      salesPersons: salesPersons ?? this.salesPersons,
      customers: customers ?? this.customers,
    );
  }

  @override
  List<Object?> get props => [dateRangeType, salesPersons, customers];
}
