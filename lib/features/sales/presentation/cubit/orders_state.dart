import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';

class OrdersListState extends Equatable {
  const OrdersListState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.visibleItems = const [],
    this.query = '',
    this.statusFilter,
    this.salesRepFilter,
    this.errorMessage,
  });

  final ListStatus status;
  final List<SalesOrder> items;
  final List<SalesOrder> visibleItems;
  final String query;
  final String? statusFilter;
  final String? salesRepFilter;
  final String? errorMessage;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;
  bool get filtersActive =>
      query.trim().isNotEmpty ||
      statusFilter != null ||
      salesRepFilter != null;

  OrdersListState copyWith({
    ListStatus? status,
    List<SalesOrder>? items,
    List<SalesOrder>? visibleItems,
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? salesRepFilter,
    bool clearSalesRepFilter = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrdersListState(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      salesRepFilter:
          clearSalesRepFilter ? null : (salesRepFilter ?? this.salesRepFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        visibleItems,
        query,
        statusFilter,
        salesRepFilter,
        errorMessage,
      ];
}
